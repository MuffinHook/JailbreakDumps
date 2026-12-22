local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local DealerGaugePuzzleClient = require(ReplicatedStorage.DealershipRobbery.DealerGaugePuzzleClient)
local DealerGlassClient = require(ReplicatedStorage.DealershipRobbery.DealerGlassClient)
local DealershipRobberyConsts = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyConsts)
local DealershipRobberyUtils = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyUtils)
local DoorConsts = require(ReplicatedStorage.Door2.DoorConsts)
local DoorUtils = require(ReplicatedStorage.Door2.DoorUtils)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local InventoryItemBinder = require(ReplicatedStorage.Inventory.InventoryItemBinder)
local InventoryItemSystem = require(ReplicatedStorage.Inventory.InventoryItemSystem)
local Format = require(ReplicatedStorage.Module.Format)
local UI = require(ReplicatedStorage.Module.UI)
local Settings = require(ReplicatedStorage.Resource.Settings)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local RobberyUtils = require(ReplicatedStorage.Robbery.RobberyUtils)
local Audio = require(ReplicatedStorage.Std.Audio)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Binder = require(ReplicatedStorage.Std.Binder)
local Maid = require(ReplicatedStorage.Std.Maid)
local Promise = require(ReplicatedStorage.Std.Promise)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local DealershipRobberyBinder = {}

DealershipRobberyBinder.__index = DealershipRobberyBinder
setmetatable(DealershipRobberyBinder, BaseObject)

function DealershipRobberyBinder.new(p1)
    local self = BaseObject.new(p1)

    setmetatable(self, DealershipRobberyBinder)
    self.glass = DealerGlassClient.new(p1)
    self.maid:GiveTask(self.glass)
    self.gaugePuzzle = DealerGaugePuzzleClient.new(p1)
    self.maid:GiveTask(self.gaugePuzzle)
    self:_setupLasers()
    self:_setupOfficeDoors()
    self:_setupKeyCabinets()
    self:_setupAlarm()

    local function handleProgressionState()
        local maid = Maid.new()

        self.maid.progressionMaid = maid

        if self:IsPlayerInRobbery(Players.LocalPlayer) then
            self:_launchProgressionState(DealershipRobberyUtils.getProgressionState(self.obj), maid)
        end
    end

    self.maid:GiveTask(DealershipRobberyUtils.getProgressionStateChangedSignal(self.obj):Connect(handleProgressionState))

    local function handleStatus()
        local maid = Maid.new()

        self.maid.currRobberyMaid = maid

        if self:IsPlayerInRobbery(Players.LocalPlayer)
            and RobberyUtils.getStatus(self.obj) == RobberyConsts.ENUM_STATUS.STARTED then
            self:_launchStarted(maid)
        end
    end

    self.maid:GiveTask(RobberyUtils.getStatusChangedSignal(self.obj):Connect(handleStatus))

    local function handleLocalPlayerInRobbery()
        local maid = Maid.new()

        self.maid.currRobberyMaid = maid

        if self:IsPlayerInRobbery(Players.LocalPlayer)
            and RobberyUtils.getStatus(self.obj) == RobberyConsts.ENUM_STATUS.STARTED then
            self:_launchStarted(maid)
        end

        local maid2 = Maid.new()

        self.maid.progressionMaid = maid2

        if self:IsPlayerInRobbery(Players.LocalPlayer) then
            self:_launchProgressionState(DealershipRobberyUtils.getProgressionState(self.obj), maid2)
        end
    end

    local maid = Maid.new()

    self.maid.currRobberyMaid = maid

    if self:IsPlayerInRobbery(Players.LocalPlayer)
        and RobberyUtils.getStatus(self.obj) == RobberyConsts.ENUM_STATUS.STARTED then
        self:_launchStarted(maid)
    end

    local maid2 = Maid.new()

    self.maid.progressionMaid = maid2

    if self:IsPlayerInRobbery(Players.LocalPlayer) then
        self:_launchProgressionState(DealershipRobberyUtils.getProgressionState(self.obj), maid2)
    end

    self.maid:GiveTask(RxInstanceUtils.observeOneChildNamed(self.obj, DealershipRobberyConsts.PLAYERS_IN_ROBBERY_FOLDER_NAME, function(p2, maid)
        maid:GiveTask(RxInstanceUtils.observeChildren(p2, function(p3, p4)
            if p3.Name == tostring(Players.LocalPlayer.UserId) then
                local maid = Maid.new()

                self.maid.currRobberyMaid = maid

                if self:IsPlayerInRobbery(Players.LocalPlayer)
                    and RobberyUtils.getStatus(self.obj) == RobberyConsts.ENUM_STATUS.STARTED then
                    self:_launchStarted(maid)
                end

                local maid2 = Maid.new()

                self.maid.progressionMaid = maid2

                if self:IsPlayerInRobbery(Players.LocalPlayer) then
                    self:_launchProgressionState(DealershipRobberyUtils.getProgressionState(self.obj), maid2)
                end

                p4:GiveTask(p3.Changed:Connect(handleLocalPlayerInRobbery))
            end
        end))
    end))

    return self
end

function DealershipRobberyBinder._setupLasers(self)
    local lastTime = 0

    local function onTouched(instance, hit)
        local Character = Players.LocalPlayer.Character

        if not Character or hit.Parent ~= Character then
            return
        end

        local Humanoid = Character:FindFirstChildOfClass("Humanoid")

        if not Humanoid
            or Humanoid.Health <= 0
            or Humanoid:GetLimb(hit) == Enum.Limb.Unknown
            or Players.LocalPlayer:GetAttribute(DealershipRobberyConsts.GETAWAY_CUTSCENE_ACTIVE_ATTR_NAME) then
            return
        end

        local now = os.clock()

        if now - lastTime < DealershipRobberyConsts.LASER_HIT_COOLDOWN then
            return
        end

        lastTime = now

        local laserHitRemote = self.obj:FindFirstChild(DealershipRobberyConsts.LASER_HIT_REMOTE_NAME)

        if laserHitRemote then
            laserHitRemote:FireServer(instance)
        end
    end

    self.maid:GiveTask(RxInstanceUtils.observeOneChildNamed(self.obj, DealershipRobberyConsts.MOVING_LASERS_NAME, function(p6, maid)
        maid:GiveTask(RxInstanceUtils.observeDescendants(p6, function(instance, maid)
            if instance:IsA("BasePart") and instance.Name == DealershipRobberyConsts.LASER_BEAM_NAME then
                maid:GiveTask(instance.Touched:Connect(function(hit)
                    onTouched(instance, hit)
                end))
            end
        end))
    end))
end

function DealershipRobberyBinder._setupOfficeDoors(self)
    self.maid:GiveTask(RxInstanceUtils.observeOneChildNamed(self.obj, DealershipRobberyConsts.OFFICE_DOORS_NAME, function(p8, maid)
        maid:GiveTask(RxInstanceUtils.observeChildren(p8, function(validRoot, maid)
            if validRoot:IsA("Model") then
                maid:GiveTask(RxInstanceUtils.observeDescendants(validRoot, function(attachment, maid)
                    if attachment:IsA("Attachment")
                        and attachment.Name == DealershipRobberyConsts.OFFICE_DOOR_PROMPT_NAME
                        and attachment.Parent.Name == DealershipRobberyConsts.OFFICE_DOOR_HANDLE_NAME then
                        self:_setupOfficeDoorPrompt(validRoot, attachment, maid)
                    end
                end))
            end
        end))
    end))
end

function DealershipRobberyBinder._setupOfficeDoorPrompt(p9: table, validRoot, attachment, maid)
    local Parent = attachment.Parent
    local v1, t2

    local function stopJiggle()
        t2 = nil

        if v1 then
            v1()
            v1 = nil

            if not DoorUtils.getOpen(validRoot) then
                DoorUtils.setPctOpen(validRoot, 0)
            end
        end
    end

    local function moveDoor(p10: number, p11: number, p12)
        DoorUtils.setDuration(validRoot, p11 / DealershipRobberyConsts.OFFICE_DOOR_JIGGLE_PCT)
        DoorUtils.setEasingStyle(validRoot, p12)
        DoorUtils.setEasingDirection(validRoot, Enum.EasingDirection.Out)
        DoorUtils.setPctOpen(validRoot, p10)
    end

    local function jiggle()
        if DoorUtils.getOpen(validRoot) then
            return
        end

        if not v1 then
            local duration = validRoot:GetAttribute(DoorConsts.DURATION_ATTR_NAME)
            local easingStyle = validRoot:GetAttribute(DoorConsts.EASING_STYLE_ATTR_NAME)
            local easingDirection = validRoot:GetAttribute(DoorConsts.EASING_DIRECTION_ATTR_NAME)

            local function v2()
                validRoot:SetAttribute(DoorConsts.DURATION_ATTR_NAME, duration)
                validRoot:SetAttribute(DoorConsts.EASING_STYLE_ATTR_NAME, easingStyle)
                validRoot:SetAttribute(DoorConsts.EASING_DIRECTION_ATTR_NAME, easingDirection)
            end

            v1 = v2
        end

        local t3 = {}

        t2 = t3

        local OFFICE_DOOR_JIGGLE_OUT_TIME = DealershipRobberyConsts.OFFICE_DOOR_JIGGLE_OUT_TIME
        local OFFICE_DOOR_JIGGLE_RETURN_TIME = DealershipRobberyConsts.OFFICE_DOOR_JIGGLE_RETURN_TIME
        local OFFICE_DOOR_JIGGLE_PCT = DealershipRobberyConsts.OFFICE_DOOR_JIGGLE_PCT

        DoorUtils.setDuration(validRoot, OFFICE_DOOR_JIGGLE_OUT_TIME / DealershipRobberyConsts.OFFICE_DOOR_JIGGLE_PCT)
        DoorUtils.setEasingStyle(validRoot, Enum.EasingStyle.Quad)
        DoorUtils.setEasingDirection(validRoot, Enum.EasingDirection.Out)
        DoorUtils.setPctOpen(validRoot, OFFICE_DOOR_JIGGLE_PCT)
        task.delay(OFFICE_DOOR_JIGGLE_OUT_TIME, function()
            if t2 ~= t3 then
                return
            end

            DoorUtils.setDuration(
                validRoot,
                OFFICE_DOOR_JIGGLE_RETURN_TIME / DealershipRobberyConsts.OFFICE_DOOR_JIGGLE_PCT
            )
            DoorUtils.setEasingStyle(validRoot, Enum.EasingStyle.Elastic)
            DoorUtils.setEasingDirection(validRoot, Enum.EasingDirection.Out)
            DoorUtils.setPctOpen(validRoot, 0)
            task.delay(OFFICE_DOOR_JIGGLE_RETURN_TIME, function()
                if t2 == t3 then
                    t2 = nil

                    if v1 then
                        v1()
                        v1 = nil

                        if not DoorUtils.getOpen(validRoot) then
                            DoorUtils.setPctOpen(validRoot, 0)
                        end
                    end
                end
            end)
        end)
    end

    maid:GiveTask(DoorUtils.getDoorOpenChangedSignal(validRoot):Connect(function()
        if DoorUtils.getOpen(validRoot) then
            t2 = nil

            if v1 then
                v1()
                v1 = nil

                if not DoorUtils.getOpen(validRoot) then
                    DoorUtils.setPctOpen(validRoot, 0)
                end
            end
        end
    end))
    maid:GiveTask(stopJiggle)

    local t1 = {
        Name = "Open Door",
        Mash = true,
        PreUpdatePeriod = 0.25,
        Attachment = attachment,
        ValidRoot = validRoot,
        MashCount = DealershipRobberyConsts.OFFICE_DOOR_MASH_COUNT,
        MashDecay = DealershipRobberyConsts.OFFICE_DOOR_MASH_DECAY,
        MashDecayDelay = DealershipRobberyConsts.OFFICE_DOOR_MASH_DECAY_DELAY,
        Dist = DealershipRobberyConsts.OFFICE_DOOR_PROMPT_DIST,
        MashCallback = function(_, _, p15)
            Audio.ObjectLocal(Parent, DealershipRobberyConsts.OFFICE_DOOR_JIGGLE_SOUND_ID, {
                Volume = DealershipRobberyConsts.OFFICE_DOOR_JIGGLE_SOUND_VOLUME,
                Pitch = 0.9 + math.random() * 0.2,
                MaxPlaybackTime = DealershipRobberyConsts.OFFICE_DOOR_JIGGLE_SOUND_MAX_TIME or nil
            })

            if p15 < 1 then
                jiggle()
            end
        end,
        Callback = function(_, p17)
            if not p17 then
                return
            end

            t2 = nil

            if v1 then
                v1()
                v1 = nil

                if not DoorUtils.getOpen(validRoot) then
                    DoorUtils.setPctOpen(validRoot, 0)
                end
            end

            local officeDoorOpenRemote = p9.obj:FindFirstChild(DealershipRobberyConsts.OFFICE_DOOR_OPEN_REMOTE_NAME)

            if officeDoorOpenRemote then
                officeDoorOpenRemote:FireServer(validRoot)
            end

            return true
        end,
        PreUpdateFun = function(p18)
            p18.Enabled = not DoorUtils.getOpen(validRoot)
                and RobberyUtils.getStatus(p9.obj) ~= RobberyConsts.ENUM_STATUS.CLOSED
        end
    }

    maid:GiveTask(UI.CircleAction.Add(t1, attachment))
end

function DealershipRobberyBinder._isLocalCriminal(_)
    return PlayerUtils.getTeamId(Players.LocalPlayer) == Settings.EnumTeam.Criminal
end

function DealershipRobberyBinder._isLocalInRobbery(self)
    local Character = Players.LocalPlayer.Character
    local v3 = Character and Character:FindFirstChild("HumanoidRootPart")

    return v3 ~= nil and DealershipRobberyUtils.isPointInActiveRobberyRegion(self.obj, v3.Position)
end

function DealershipRobberyBinder._setupKeyCabinets(self)
    self.maid:GiveTask(RxInstanceUtils.observeOneChildNamed(self.obj, DealershipRobberyConsts.KEY_CABINETS_NAME, function(p22, maid)
        maid:GiveTask(RxInstanceUtils.observeDescendants(p22, function(attachment, maid)
            local v4 = attachment:IsA("Attachment") and attachment.Name == DealershipRobberyConsts.DRAWER_PROMPT_NAME
            local v5 = attachment:IsA("Model") and attachment.Name == DealershipRobberyConsts.DRAWER_KEY_NAME
            local v6 = attachment:IsA("Model") and attachment.Name == DealershipRobberyConsts.DRAWER_LOOT_NAME

            if not v4 and not v5 and not v6 then
                return
            end

            local drawer = DealershipRobberyUtils.getDrawerFromDescendant(p22, attachment)

            if not drawer then
                return
            end

            if v4 then
                self:_setupDrawerPrompt(drawer, attachment, maid)
            elseif v5 then
                self:_setupDrawerPickupPrompt(drawer, attachment, maid, {
                    name = "Grab Car Keys",
                    hideWhileHasItem = true,
                    itemName = DealershipRobberyConsts.KEY_ITEM_NAME
                })
            else
                self:_setupDrawerLootPrompt(drawer, attachment, maid)
            end
        end))
    end))
end

local function isDrawerOpen(drawer)
    return (DoorUtils.getPctOpen(drawer) or 0) > 0
end

function DealershipRobberyBinder._setupDrawerPrompt(p23: table, validRoot, attachment, maid)
    local t4 = {
        Name = "Open Drawer",
        Timed = false,
        PreUpdatePeriod = 0.25,
        Attachment = attachment,
        ValidRoot = validRoot,
        Dist = DealershipRobberyConsts.DRAWER_PROMPT_DIST,
        HintDist = DealershipRobberyConsts.DRAWER_PROMPT_DIST + 10,
        Callback = function(_, p25)
            if not p25 then
                return
            end

            local drawerOpenRemote = p23.obj:FindFirstChild(DealershipRobberyConsts.DRAWER_OPEN_REMOTE_NAME)

            if drawerOpenRemote then
                drawerOpenRemote:FireServer(validRoot)
            end

            return true
        end,
        PreUpdateFun = function(p26)
            p26.Enabled = RobberyUtils.getStatus(p23.obj) == RobberyConsts.ENUM_STATUS.STARTED
                and DealershipRobberyUtils.isDrawerActive(validRoot)
                and not ((DoorUtils.getPctOpen(validRoot) or 0) > 0)
                and p23:_isLocalCriminal()
                and p23:_isLocalInRobbery()
        end
    }

    maid:GiveTask(UI.CircleAction.Add(t4, attachment))
end

function DealershipRobberyBinder._setupDrawerLootPrompt(self: table, drawer, instance, maid)
    local drawerLootCash = instance:GetAttribute(DealershipRobberyConsts.DRAWER_LOOT_CASH_ATTR_NAME)
    local drawerLootItem = instance:GetAttribute(DealershipRobberyConsts.DRAWER_LOOT_ITEM_ATTR_NAME)

    self:_setupDrawerPickupPrompt(drawer, instance, maid, {
        name = "Grab " .. (if drawerLootCash then Format.Currency(drawerLootCash) else (drawerLootItem or "Loot"):gsub("(%l)(%u)", "%1 %2")),
        itemName = drawerLootItem
    })
end

local function observeLocalHasItem(itemName: string, callback: (...any) -> ...any)
    local maid = Maid.new()
    local v7

    local function update()
        local v9 = InventoryItemSystem.playerHasItem(Players.LocalPlayer, itemName)

        if v9 ~= v7 then
            v7 = v9
            callback(v9)
        end
    end

    local function handleItemChanged(inventoryItem)
        if inventoryItem:GetName() == itemName then
            maid.deferredUpdate = task.defer(update)
        end
    end

    maid:GiveTask(InventoryItemBinder:GetClassAddedSignal():Connect(handleItemChanged))
    maid:GiveTask(InventoryItemBinder:GetClassRemovingSignal():Connect(handleItemChanged))

    local v8 = InventoryItemSystem.playerHasItem(Players.LocalPlayer, itemName)

    if v8 ~= v7 then
        v7 = v8
        callback(v8)
    end

    return maid
end

function DealershipRobberyBinder._setupDrawerPickupPrompt(self: table, drawer, instance, maid, p29: table)
    local v10 = false
    local v11 = false
    local updateSpecEnabled

    local function update()
        local v12 = v11 or v10 and p29.hideWhileHasItem == true

        for _, descendant in instance:GetDescendants() do
            if descendant:IsA("BasePart") then
                descendant.LocalTransparencyModifier = if v12 then 1 else 0
            end
        end

        if updateSpecEnabled then
            updateSpecEnabled()
        end
    end

    if p29.itemName then
        maid:GiveTask((observeLocalHasItem(p29.itemName, function(p30)
            v10 = p30

            if p30 and p29.hideWhileHasItem then
                v11 = false
                maid.pickupPrediction = nil
            end

            update()
        end)))
    end

    maid:GiveTask(RxInstanceUtils.observeProperty(instance, "PrimaryPart", function(part, maid2)
        if not part then
            return
        end

        local t5 = {
            NoRay = true,
            Timed = true,
            PreUpdatePeriod = 0.25,
            Part = part,
            ValidRoot = instance,
            Name = p29.name,
            Duration = DealershipRobberyConsts.DRAWER_PICKUP_DURATION,
            Dist = DealershipRobberyConsts.DRAWER_PICKUP_PROMPT_DIST,
            HintDist = DealershipRobberyConsts.DRAWER_PICKUP_PROMPT_DIST + 10,
            Callback = function(_, p32)
                if not p32 then
                    return
                end

                v11 = true
                update()

                local drawerPickupRemote = self.obj:FindFirstChild(DealershipRobberyConsts.DRAWER_PICKUP_REMOTE_NAME)

                if drawerPickupRemote then
                    drawerPickupRemote:FireServer(instance)
                end

                Audio.ObjectLocal(Players.LocalPlayer, 8473658289, {
                    Volume = 0.75
                })
                maid.pickupPrediction = task.delay(DealershipRobberyConsts.DRAWER_PICKUP_PREDICTION_TIMEOUT, function()
                    maid.pickupPrediction = nil
                    v11 = false
                    update()
                end)

                return true
            end
        }

        local function updateSpecEnabled2()
            local enabled = not v10

            if enabled then
                enabled = not v11

                if enabled then
                    enabled = false

                    if RobberyUtils.getStatus(self.obj) == RobberyConsts.ENUM_STATUS.STARTED then
                        enabled = if not ((DoorUtils.getPctOpen(drawer) or 0) > 0) then false else true

                        if enabled then
                            enabled = self:_isLocalCriminal() and self:_isLocalInRobbery()
                        end
                    end
                end
            end

            t5.Enabled = enabled
        end

        t5.PreUpdateFun = updateSpecEnabled2
        maid2:GiveTask(UI.CircleAction.Add(t5, instance))
        updateSpecEnabled = updateSpecEnabled2
        maid2:GiveTask(function()
            updateSpecEnabled = nil
        end)
        update()
        maid2:GiveTask(DoorUtils.getDoorPctOpenChangedSignal(drawer):Connect(updateSpecEnabled2))
    end))
end

function DealershipRobberyBinder._setupAlarm(self)
    local function handleAlarm()
        if not DealershipRobberyUtils.getAlarmOn(self.obj) then
            self.maid.alarmMaid = nil
        else
            if self.maid.alarmMaid then
                return
            end

            local maid = Maid.new()

            self.maid.alarmMaid = maid
            self:_launchAlarm(maid)
        end
    end

    self.maid:GiveTask(DealershipRobberyUtils.getAlarmOnChangedSignal(self.obj):Connect(handleAlarm))

    if not DealershipRobberyUtils.getAlarmOn(self.obj) then
        self.maid.alarmMaid = nil
    else
        if self.maid.alarmMaid then
            return
        end

        local maid = Maid.new()

        self.maid.alarmMaid = maid
        self:_launchAlarm(maid)
    end
end

function DealershipRobberyBinder._launchAlarm(self, maid)
    local t6 = {}

    for _, child in self.obj.DealerVehicles:GetChildren() do
        local CarAlarm = child.CarAlarm
        local spotLights = {}

        for _, descendant in CarAlarm:GetDescendants() do
            if descendant:IsA("SpotLight") then
                table.insert(spotLights, descendant)
            end
        end

        table.insert(t6, {
            headlights = child.Headlights,
            brakelights = child.Brakelights,
            spotLights = spotLights,
            offset = math.random() * 0.5 * 2
        })
        maid:GiveTask((Audio.ObjectLocal(CarAlarm, DealershipRobberyConsts.CAR_ALARM_SOUND_ID, {
            Looped = true,
            Volume = DealershipRobberyConsts.CAR_ALARM_VOLUME,
            TimePosition = math.random() * 3
        })))
    end

    local function setLightsOn(value, isOn: boolean)
        value.isOn = isOn

        local material = if isOn then Enum.Material.Neon else Enum.Material.SmoothPlastic

        value.headlights.Material = material
        value.brakelights.Material = material
        value.headlights.Color = if isOn then Color3.fromRGB(213, 178, 79) else Color3.fromRGB(120, 120, 120)
        value.brakelights.Color = if isOn then Color3.fromRGB(213, 178, 79) else Color3.fromRGB(247, 88, 46)

        for _, spotLight in value.spotLights do
            spotLight.Enabled = isOn
        end
    end

    local startTime = os.clock()

    maid:GiveTask(RunService.Heartbeat:Connect(function()
        local elapsed = os.clock() - startTime

        for _, value in t6 do
            local isOn = (elapsed + value.offset) // 0.5 % 2 == 0

            if isOn ~= value.isOn then
                setLightsOn(value, isOn)
            end
        end
    end))
    maid:GiveTask(function()
        for _, value in t6 do
            setLightsOn(value, false)
        end
    end)
end

function DealershipRobberyBinder.IsPlayerInRobbery(self: table, player)
    return DealershipRobberyUtils.getIsPlayerInRobbery(self.obj, player)
end

function DealershipRobberyBinder._launchStarted(self, maid)
    self:_playMusic(maid)
end

function DealershipRobberyBinder._playMusic(self, maid)
    local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

    local function makeTrack(p38: number)
        return Audio.ObjectLocal(PlayerGui, p38, {
            DoNotPlay = true,
            Looped = true,
            Volume = 0,
            GroupName = "RobberyMusic"
        })
    end

    local MUSIC_SOUND_ID = DealershipRobberyConsts.MUSIC_SOUND_ID
    local sound = Audio.ObjectLocal(PlayerGui, MUSIC_SOUND_ID, {
        DoNotPlay = true,
        Looped = true,
        Volume = 0,
        GroupName = "RobberyMusic"
    })
    local MUSIC_ALARM_SOUND_ID = DealershipRobberyConsts.MUSIC_ALARM_SOUND_ID

    if MUSIC_ALARM_SOUND_ID then
        local MUSIC_ALARM_SOUND_ID2 = DealershipRobberyConsts.MUSIC_ALARM_SOUND_ID

        MUSIC_ALARM_SOUND_ID = Audio.ObjectLocal(PlayerGui, MUSIC_ALARM_SOUND_ID2, {
            DoNotPlay = true,
            Looped = true,
            Volume = 0,
            GroupName = "RobberyMusic"
        })
    end

    task.spawn(function()
        ContentProvider:PreloadAsync({ sound, MUSIC_ALARM_SOUND_ID })
        sound:Play()
        MUSIC_ALARM_SOUND_ID:Play()
    end)

    local promise

    local function fadeTo(p39: number, p40: number, p41: number)
        if promise then
            promise:cancel()
        end

        local t7 = { Audio.promiseFadeTo(sound, p39, p41) }

        if MUSIC_ALARM_SOUND_ID then
            table.insert(t7, Audio.promiseFadeTo(MUSIC_ALARM_SOUND_ID, p40, p41))
        end

        promise = Promise.all(t7)

        return promise
    end

    local v13 = false

    local function update(p42: number)
        if v13 then
            return
        end

        if not DealershipRobberyUtils.getAlarmOn(self.obj) then
            fadeTo(DealershipRobberyConsts.MUSIC_VOLUME, 0, p42)
        elseif MUSIC_ALARM_SOUND_ID then
            fadeTo(0, DealershipRobberyConsts.MUSIC_ALARM_VOLUME, p42)
        else
            fadeTo(DealershipRobberyConsts.MUSIC_ALARM_VOLUME, 0, p42)
        end
    end

    update(DealershipRobberyConsts.MUSIC_FADE_IN_TIME)
    maid:GiveTask(DealershipRobberyUtils.getAlarmOnChangedSignal(self.obj):Connect(function()
        update(DealershipRobberyConsts.MUSIC_ALARM_RAMP_TIME)
    end))

    local function checkCutscene()
        if not v13 and Players.LocalPlayer:GetAttribute(DealershipRobberyConsts.GETAWAY_CUTSCENE_ACTIVE_ATTR_NAME) then
            v13 = true
            fadeTo(0, 0, DealershipRobberyConsts.MUSIC_CUTSCENE_FADE_OUT_TIME)
        end
    end

    maid:GiveTask(Players.LocalPlayer:GetAttributeChangedSignal(DealershipRobberyConsts.GETAWAY_CUTSCENE_ACTIVE_ATTR_NAME):Connect(checkCutscene))

    if not v13 and Players.LocalPlayer:GetAttribute(DealershipRobberyConsts.GETAWAY_CUTSCENE_ACTIVE_ATTR_NAME) then
        v13 = true
        fadeTo(0, 0, DealershipRobberyConsts.MUSIC_CUTSCENE_FADE_OUT_TIME)
    end

    maid:GiveTask(function()
        fadeTo(0, 0, DealershipRobberyConsts.MUSIC_FADE_OUT_TIME):finally(function()
            sound:Destroy()

            if MUSIC_ALARM_SOUND_ID then
                MUSIC_ALARM_SOUND_ID:Destroy()
            end
        end)
    end)
end

function DealershipRobberyBinder._launchProgressionState(self: table, _: number?, _)
end

return Binder.new(DealershipRobberyConsts.TAG_NAME, DealershipRobberyBinder)
