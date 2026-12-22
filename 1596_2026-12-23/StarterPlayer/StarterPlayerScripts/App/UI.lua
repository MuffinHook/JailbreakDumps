local GroupService = game:GetService("GroupService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local Maid = require(ReplicatedStorage.Std.Maid)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local GameUtil = require(ReplicatedStorage.Game.GameUtil)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local Settings = require(ReplicatedStorage.Resource.Settings)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local Utils = require(ReplicatedStorage.EzUi.Utils)
local Notification = require(ReplicatedStorage.Game.Notification)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local CashBuyUI = require(ReplicatedStorage.Game.CashBuyUI)
local Players = game:GetService("Players")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local VehicleWeaponConsts = require(ReplicatedStorage.Game.Vehicle.VehicleWeaponConsts)
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local Runtime = require(ReplicatedStorage.ActionButton.UI.Runtime)
local AdminPermUtils = require(ReplicatedStorage.App.AdminPermUtils)
require(ReplicatedStorage.App.UI.TopbarHolder)
local SidebarHolder = require(ReplicatedStorage.App.UI.SidebarHolder)
local BigButtonService = require(ReplicatedStorage.App.BigButtonService)
local ItemUtils = require(ReplicatedStorage.App.ItemUtils)
local BigMinimap = require(ReplicatedStorage.App.UI.BigMinimap)
require(ReplicatedStorage.App.UI.MinimapRodux)
local MinimapConsts = require(ReplicatedStorage.App.MinimapConsts)
local MinimapService = require(ReplicatedStorage.App.MinimapService)
require(ReplicatedStorage.App.RunConsts)
local Bounty = require(ReplicatedStorage.App.UI.Bounty)
local CashRodux = require(ReplicatedStorage.App.UI.CashRodux)
local SidebarMinimapHolder = require(ReplicatedStorage.App.UI.SidebarMinimapHolder)
local CenterMessage = require(ReplicatedStorage.App.UI.CenterMessage)
local TrackService = require(ReplicatedStorage.RaceTrack.TrackService)
local SidebarUI = require(ReplicatedStorage.Game.SidebarUI)
local Speedometer = require(ReplicatedStorage.Speedometer.UI.Speedometer)
local SpeedometerUtils = require(ReplicatedStorage.Speedometer.SpeedometerUtils)
local HotbarSystem = require(ReplicatedStorage.Hotbar.HotbarSystem)
local HudVisibility = require(ReplicatedStorage.App.HudVisibility)
local Viewer = require(ReplicatedStorage.CCTV.UI.Viewer)
local CCTVService = require(ReplicatedStorage.CCTV.CCTVService)
local CmdrExtSystem = require(ReplicatedStorage.CmdrExt.CmdrExtSystem)
local GameSettingsService = require(ReplicatedStorage.GameSettings.GameSettingsService)
local gameSettingType = require(ReplicatedStorage.GameSettings.gameSettingType)
local gameSettingCategory = require(ReplicatedStorage.GameSettings.gameSettingCategory)
local ActionButtonKeybindService = require(ReplicatedStorage.GameSettings.ActionButtonKeybindService)
local TabContainer = require(ReplicatedStorage.EzUi.TabContainer)
local store = require(ReplicatedStorage.App.store)
local Garage = require(ReplicatedStorage.Garage.UI.Garage)
local GarageUtils = require(ReplicatedStorage.Garage.GarageUtils)
local GarageConsts = require(ReplicatedStorage.Garage.GarageConsts)
local CasinoKeypad = require(ReplicatedStorage.Casino.UI.CasinoKeypad)
local ChatUtils = require(ReplicatedStorage.Chat.ChatUtils)
local DamageIndicators = require(ReplicatedStorage.DamageIndicator.UI.DamageIndicators)
local LikePromptRodux = require(ReplicatedStorage.LikePrompt.UI.LikePromptRodux)
local Confirmation = require(ReplicatedStorage.Module.Confirmation)
local Trade = require(ReplicatedStorage.Trade.UI.Trade)
local TradeInitiations = require(ReplicatedStorage.Trade.UI.TradeInitiations)
local TradeResult = require(ReplicatedStorage.Trade.UI.TradeResult)
local RewardSpinner = require(ReplicatedStorage.RewardSpinner.UI.RewardSpinner)
local Safes = require(ReplicatedStorage.Safes.UI.Safes)
local SaleConsts = require(ReplicatedStorage.Sale.SaleConsts)
local SpawnSelection = require(ReplicatedStorage.SpawnSelection.UI.SpawnSelection)
local SpawnSelectionService = require(ReplicatedStorage.SpawnSelection.SpawnSelectionService)
local ChooseSpawn = require(ReplicatedStorage.SpawnSelection.UI.ChooseSpawn)
local SpawnSelectionConsts = require(ReplicatedStorage.SpawnSelection.SpawnSelectionConsts)
local String = require(ReplicatedStorage.Std.String)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local GarageConsts2 = require(ReplicatedStorage.Game.Garage.GarageConsts)
require(ReplicatedStorage.Inventory.InventoryItemSystem)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local TooltipRodux = require(ReplicatedStorage.Tooltip.UI.TooltipRodux)
local OtherTradeServerListRodux = require(ReplicatedStorage.Trade.UI.OtherTradeServerListRodux)
local world = RunUtils.getWorld()
local App = Roact.Component:extend("App")

App.defaultProps = {
    mapImageWidth = 512,
    mapImageHeight = 512,
    mapImageId = assert(MinimapConsts.MAP_IMAGE_ID[world], "missing mapImageId"),
    mapWorldWidth = assert(MinimapConsts.MAP_WORLD_WIDTH[world], "missing mapWorldWidth"),
    mapWorldHeight = assert(MinimapConsts.MAP_WORLD_HEIGHT[world], "missing mapWorldHeight"),
    mapWorldCenterX = assert(MinimapConsts.MAP_WORLD_CENTER_X[world], "missing mapWorldCenterX"),
    mapWorldCenterY = assert(MinimapConsts.MAP_WORLD_CENTER_Y[world], "missing mapWorldCenterY")
}

function App.init(self)
    self._maid = Maid.new()
    self:setState({
        controlsEnabled = true,
        minimapOpen = true,
        megamapOpen = false,
        bounty = 0,
        speedometerEnabled = false,
        vehicleLocked = false,
        missilesEnabled = false,
        devPanelVisible = false,
        garageVisible = false,
        garageConfirmOpen = false,
        useKmh = false,
        teamColor = Settings.TeamColor[GameUtil.Team],
        isSmallScreen = Utils.isSmallScreen(),
        isTouch = InputUtils.isTouch(),
        hudHidden = HudVisibility.isHidden()
    })
    self._maid:GiveTask(HudVisibility.changed:Connect(function(hudHidden)
        self:setState({
            hudHidden = hudHidden
        })
    end))
    self._maid:GiveTask(Utils.getViewportSizeChangedSignal():Connect(function()
        self:setState({
            isSmallScreen = Utils.isSmallScreen()
        })
    end))
    self._maid:GiveTask(InputUtils.onInputTypeChanged:Connect(function()
        self:setState({
            isTouch = InputUtils.isTouch()
        })
    end))
    self._maid:GiveTask(RxInstanceUtils.observeOneChildNamed(Players.LocalPlayer, "ChoosingTeam", function(choosingTeam, maid)
        local function handler(p2)
            self:setState({
                controlsEnabled = not p2
            })
        end

        maid:GiveTask(choosingTeam.Changed:Connect(handler))
        self:setState({
            controlsEnabled = not choosingTeam.Value
        })
    end))
    self._maid:GiveTask(GameUtil.OnTeamChanged:Connect(function(p3)
        self:setState({
            teamColor = Settings.TeamColor[p3]
        })
    end))

    local function updateBounty()
        self:setState({
            bounty = GameUtil.bounty
        })
    end

    self:setState({
        bounty = GameUtil.bounty
    })
    self._maid:GiveTask(GameUtil.onBountyChanged:Connect(updateBounty))
    self._spdDistance, self._updateSpdDistance = Roact.createBinding(123456)
    self._spdSpeed, self._updateSpdSpeed = Roact.createBinding(878)
    self._spdAccelRatio, self._updateSpdAccelRatio = Roact.createBinding(0)

    local t1 = {
        name = "hotbarWithSpeedometer",
        title = "Hotbar With Speedometer",
        defaultValue = false,
        order = 51,
        type = gameSettingType.Checkbox,
        category = gameSettingCategory.Vehicles
    }

    GameSettingsService.add(t1)

    local function handleSetting(setting)
        if VehicleUtils.GetLocalVehiclePacket and VehicleUtils.GetLocalVehiclePacket() then
            if setting then
                HotbarSystem.show()
            else
                HotbarSystem.hide()
            end
        end
    end

    local value = t1:getValue()

    if VehicleUtils.GetLocalVehiclePacket and VehicleUtils.GetLocalVehiclePacket() then
        if value then
            HotbarSystem.show()
        else
            HotbarSystem.hide()
        end
    end

    t1.onChanged:Connect(handleSetting)

    local t2 = {
        name = "useKmh",
        title = "Show Speed as KMH",
        defaultValue = false,
        order = 52,
        type = gameSettingType.Checkbox,
        category = gameSettingCategory.Vehicles
    }

    GameSettingsService.add(t2)

    local function handleUseKmhSetting(useKmh)
        self:setState({
            useKmh = useKmh
        })
    end

    self:setState({
        useKmh = t2:getValue()
    })
    t2.onChanged:Connect(handleUseKmhSetting)

    if AdminPermUtils.hasPerms(Players.LocalPlayer) then
        self._maid:GiveTask(UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if not gameProcessed
                and input.KeyCode == Enum.KeyCode.G
                and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
                and self.state.inVehicle then
                self:setState({
                    speedometerEnabled = not self.state.speedometerEnabled
                })
            end
        end))
    end

    self._maid:GiveTask(VehicleUtils.OnVehicleEntered:Connect(function(packet, p4)
        if not p4 then
            if self.state.garageVisible or self.state.garageConfirmOpen then
                packet.LockMovement = true
            end

            store:dispatch({
                type = "setInVehicle",
                inVehicle = true
            })
            store:dispatch({
                type = "setLocalVehiclePacket",
                packet = packet
            })
            self:setState({
                inVehicle = true
            })
            packet.seatMaid:GiveTask(function()
                store:dispatch({
                    type = "setInVehicle",
                    inVehicle = false
                })
                self:setState({
                    inVehicle = false,
                    garageVisible = false
                })
            end)

            local BoundingBox = packet.Model:FindFirstChild("BoundingBox")

            if BoundingBox then
                if not t1:getValue() then
                    HotbarSystem.hide()
                end

                packet.seatMaid:GiveTask(function()
                    if not t1:getValue() then
                        HotbarSystem.show()
                    end
                end)

                local isJet = packet.Make == "Jet"

                self:setState({
                    speedometerEnabled = true,
                    missilesEnabled = if packet.Bombs or packet.Rockets or isJet then true else false,
                    showMissileCount = isJet,
                    weaponLabel = packet.Bombs and packet.Rockets and "WEAPONS" or packet.Bombs and "BOMB" or "MISSILE"
                })
                packet.seatMaid:GiveTask(function()
                    self:setState({
                        speedometerEnabled = false
                    })
                end)
                self._updateSpdDistance(0)
                VehicleUtils.updateSpdBarRatio(0)
                VehicleUtils._forceUpdateNitroBar = true
                packet.seatMaid:GiveTask(RunService.Heartbeat:Connect(function()
                    local v1 = math.abs((BoundingBox.Velocity:Dot(BoundingBox.CFrame.LookVector)))
                    local lastMPHClient = SpeedometerUtils.sToH(SpeedometerUtils.studsToMi(v1))

                    VehicleUtils.LastMPHClient = lastMPHClient
                    self._updateSpdSpeed(lastMPHClient)

                    if packet.rpmVisual and packet.rpmVisualMax then
                        self._updateSpdAccelRatio(packet.rpmVisual / packet.rpmVisualMax)
                    else
                        self._updateSpdAccelRatio(v1 / 100)
                    end
                end))

                local PlayerGui = Players.LocalPlayer:FindFirstChild("PlayerGui")

                if PlayerGui then
                    local MapMakeOdometer = PlayerGui:FindFirstChild("MapMakeOdometer")

                    packet.seatMaid:GiveTask(RxInstanceUtils.observeOneChildNamed(MapMakeOdometer, packet.Make, function(p5, maid)
                        self._updateSpdDistance(SpeedometerUtils.studsToMi(p5.Value))
                        maid:GiveTask(p5.Changed:Connect(function(p6)
                            self._updateSpdDistance(SpeedometerUtils.studsToMi(p6))
                        end))
                    end))
                end

                local function updateLocked()
                    self:setState({
                        vehicleLocked = packet.Model:GetAttribute("Locked") == true,
                        speedometerLockEnabled = VehicleUtils.canLocalLock()
                    })
                end

                self:setState({
                    vehicleLocked = packet.Model:GetAttribute("Locked") == true,
                    speedometerLockEnabled = VehicleUtils.canLocalLock()
                })
                packet.seatMaid:GiveTask(packet.Model:GetAttributeChangedSignal("Locked"):Connect(updateLocked))

                local function updatePassengers()
                    local seats = VehicleUtils.getSeats(packet.Model)
                    local filtered = TableUtils.filter(seats, function(p7)
                        return p7.Player ~= Players.LocalPlayer
                    end)
                    local passengers = TableUtils.map(filtered, function(p8)
                        return p8.Player
                    end)

                    self:setState({
                        passengers = passengers,
                        speedometerEjectEnabled = #passengers > 0 and VehicleUtils.canLocalEject()
                    })
                end

                updatePassengers()

                for _, child in ipairs(packet.Model:GetChildren()) do
                    if child.Name == "Seat" or child.Name == "Passenger" then
                        local PlayerName = child:FindFirstChild("PlayerName")

                        packet.seatMaid:GiveTask(PlayerName.Changed:Connect(updatePassengers))
                    end
                end

                local Model = packet.Model:FindFirstChild("Model")

                if Model then
                    local plate = Model:FindFirstChild("plate")

                    if plate then
                        local SurfaceGui = plate:FindFirstChild("SurfaceGui")

                        if SurfaceGui then
                            local instance = SurfaceGui:FindFirstChildWhichIsA("TextLabel", true)

                            if instance then
                                self:setState({
                                    hasLicensePlate = true,
                                    licensePlateText = instance.Text
                                })
                                packet.seatMaid:GiveTask(instance:GetPropertyChangedSignal("Text"):Connect(function()
                                    self:setState({
                                        licensePlateText = instance.Text
                                    })
                                end))
                            end
                        end
                    end
                end

                local function updateMissiles()
                    self:setState({
                        missileCount = Players.LocalPlayer:GetAttribute("MissileCount") or 0,
                        missileMax = packet.Model:GetAttribute("MissileMax") or 0
                    })
                end

                updateMissiles()
                packet.seatMaid:GiveTask(Players.LocalPlayer:GetAttributeChangedSignal("MissileCount"):Connect(updateMissiles))
                packet.seatMaid:GiveTask(packet.Model:GetAttributeChangedSignal("MissileMax"):Connect(updateMissiles))

                local function updateWeaponCooldown()
                    self:setState({
                        weaponCooldownStart = packet.Model:GetAttribute(VehicleWeaponConsts.COOLDOWN_START_ATTR_NAME)
                            or 0,
                        weaponCooldownEnd = packet.Model:GetAttribute(VehicleWeaponConsts.COOLDOWN_END_ATTR_NAME) or 0
                    })
                end

                updateWeaponCooldown()
                packet.seatMaid:GiveTask(packet.Model:GetAttributeChangedSignal(VehicleWeaponConsts.COOLDOWN_END_ATTR_NAME):Connect(updateWeaponCooldown))
            end
        end
    end))
    self._maid:GiveTask(CCTVService.onRequestPrompt:Connect(function(cctvViewerEnabled, p9)
        if cctvViewerEnabled == nil then
            cctvViewerEnabled = true
        end

        self:setState({
            cctvViewerEnabled = cctvViewerEnabled,
            cctvViewerExpireDistance = if p9 then 9999 else 20
        })
    end))
    self.consoleRef = Roact.createRef()
    self.settingsRef = Roact.createRef()
    self._maid:GiveTask(SidebarUI.onDevPanelToggle:Connect(function()
        self:setState({
            devPanelVisible = not self.state.devPanelVisible,
            devPanelCurrentPage = self.settingsRef:getValue()
        })
    end))

    local ActionButtonLayoutService = require(ReplicatedStorage.ActionButton.ActionButtonLayoutService)

    self._maid:GiveTask(ActionButtonLayoutService.onEditModeChanged:Connect(function(p10)
        if p10 then
            self:setState({
                devPanelVisible = false
            })
        end
    end))

    local function setGarageUIOpen(garageVisible)
        local v2 = GarageUtils.inVehicle() and (GarageUtils.hasPremium() or GarageUtils.inPhysicalGarage())

        if garageVisible then
            if v2 then
                local loadLastSelectionRemote = ReplicatedStorage:FindFirstChild(GarageConsts.LOAD_LAST_SELECTION_REMOTE_NAME)

                if loadLastSelectionRemote then
                    loadLastSelectionRemote:FireServer()
                end
            end

            local state = store:getState()

            store:dispatch({
                type = "setPage",
                pageName = if v2 then "Customize" else "Spawn",
                categoryName = SaleConsts.CATEGORY_NAME,
                sortId = state.garageSort,
                garageOwned = state.garageOwned
            })
        end

        self:setState({
            garageVisible = garageVisible
        })
    end

    local informUiIsOpenRemote = ReplicatedStorage:FindFirstChild(GarageConsts.INFORM_UI_IS_OPEN_REMOTE_NAME)

    informUiIsOpenRemote.OnClientEvent:Connect(setGarageUIOpen)
    self._maid:GiveTask(SidebarUI.onGarageToggle:Connect(function()
        if not self.state.garageVisible then
            local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

            if LocalVehiclePacket then
                if LocalVehiclePacket.Passenger then
                    Notification.new({
                        Title = "Garage",
                        Text = "Cannot customize as passenger."
                    })

                    return
                end

                if LocalVehiclePacket.Model:GetAttribute("DisableGarage") then
                    Notification.new({
                        Text = "Garage disabled on this vehicle."
                    })

                    return
                end
            end
        end

        informUiIsOpenRemote:FireServer(not self.state.garageVisible)
        setGarageUIOpen(not self.state.garageVisible)
    end))
    self.onClickLeaveGarage = function()
        informUiIsOpenRemote:FireServer(false)
        self:setState({
            garageVisible = false
        })
    end
    self.onClickSpawnVehicle = function(p11)
        local spawnVehicleRemote = ReplicatedStorage:FindFirstChild(GarageConsts.SPAWN_VEHICLE_REMOTE_NAME)

        if spawnVehicleRemote then
            spawnVehicleRemote:FireServer(p11.vehicleType, p11.vehicleMake)
        end

        self.onClickLeaveGarage()
    end
    self.onAttemptPurchaseVehicle = function(p12, p13)
        if p12.limited then
            return
        end

        if p12.buyInWorldPosition then
            MinimapService.addWaypoint({
                name = "BuyInWorld",
                priority = 100,
                position = p12.buyInWorldPosition
            })
            Notification.new({
                Text = "Follow the waypoint to buy this vehicle!"
            })
            self.onClickLeaveGarage()

            return
        end

        if p13.locked then
            local confirmation = Confirmation.new("You need the Pro Garage gamepass to buy this here. Otherwise, find it in the world and buy it there. Want to buy Pro Garage?")

            self:setState({
                garageVisible = false,
                garageConfirmOpen = true
            })
            confirmation.Maid:GiveTask(function()
                self:setState({
                    garageVisible = true,
                    garageConfirmOpen = false
                })
            end)
            confirmation.Maid:GiveTask(confirmation.OnYes:Connect(function()
                self.onRequestPremiumUpgrade()
            end))

            return
        end

        local vehicleMake = p12.vehicleMake
        local vehicleItemTable = ItemUtils.createVehicleItemTable(vehicleMake)
        local translatedTitle = ItemUtils.getTranslatedTitleFromItemTable(vehicleItemTable)
        local confirmation = Confirmation.new("Purchase the " .. translatedTitle .. " for $" .. String.comma(p12.price) .. "?")

        self:setState({
            garageVisible = false,
            garageConfirmOpen = true
        })
        confirmation.Maid:GiveTask(function()
            self:setState({
                garageVisible = true,
                garageConfirmOpen = false
            })
        end)
        confirmation.Maid:GiveTask(confirmation.OnYes:Connect(function()
            ReplicatedStorage:FindFirstChild(GarageConsts.PURCHASE_VEHICLE_REMOTE_NAME):FireServer(vehicleMake)
        end))
    end
    self.getRemainingDebounce = function()
        local state = store:getState()
        local garagePremium = state.garagePremium
        local garageInPhysical = state.garageInPhysical
        local elapsed = workspace:GetServerTimeNow() - PlayerUtils.getLastVehicleSpawnedAt()

        return (if not garageInPhysical then if Players.LocalPlayer:GetAttribute(GarageConsts.AERIAL_SPAWN_ATTR_NAME) then GarageConsts2.SPAWN_DEBOUNCE_PHYSICAL elseif garagePremium then GarageConsts2.SPAWN_DEBOUNCE_PREMIUM else GarageConsts2.SPAWN_DEBOUNCE_NON_PREMIUM else GarageConsts2.SPAWN_DEBOUNCE_PHYSICAL) - elapsed
    end
    self.onDeleteSlot = function(p14)
        local confirmation = Confirmation.new("Are you sure you want to delete this save slot?")

        self:setState({
            garageVisible = false,
            garageConfirmOpen = true
        })
        confirmation.Maid:GiveTask(function()
            self:setState({
                garageVisible = true,
                garageConfirmOpen = false
            })
        end)
        confirmation.Maid:GiveTask(confirmation.OnYes:Connect(function()
            store:dispatch({
                type = "deleteSaveSlot",
                name = p14
            })
        end))
    end
    self.attemptEquipGarageItem = function(p15, p16)
        local equipItemRemote = ReplicatedStorage:FindFirstChild(GarageConsts.EQUIP_ITEM_REMOTE_NAME)

        if equipItemRemote then
            equipItemRemote:FireServer(p15, p16)
        end
    end
    self.attemptFavoriteGarageItem = function(p17, p18, p19)
        local updateFavoritedRemote = ReplicatedStorage:FindFirstChild(GarageConsts.UPDATE_FAVORITED_REMOTE_NAME)

        if updateFavoritedRemote then
            updateFavoritedRemote:FireServer(p17, p18, p19)
        end
    end
    self.attemptBuyGarageItem = function(p20, p21, p22)
        local v3 = p22 and p22.groupId

        if v3 then
            local ok, result = pcall(function()
                return Players.LocalPlayer:IsInGroupAsync(v3)
            end)

            if not (ok and result) then
                Notification.new({
                    Text = "You must join the Badimo community to claim this item!"
                })

                local ok, result = pcall(function()
                    return GroupService:PromptJoinAsync(v3)
                end)

                if not ok or result ~= Enum.GroupMembershipStatus.Joined then
                    return false
                end
            end
        end

        local purchaseItemRemote = ReplicatedStorage:FindFirstChild(GarageConsts.PURCHASE_ITEM_REMOTE_NAME)

        if purchaseItemRemote then
            purchaseItemRemote:FireServer(p20, p21)
        end
    end
    self.notify = function(text)
        Notification.new({
            Text = text
        })
    end
    self.onRequestPremiumUpgrade = function()
        GamepassUtils.PromptGamepass(GamepassUtils.EnumGamepass.PremiumGarage)
    end
    self.garagePromptCashPurchase = function()
        self.onClickLeaveGarage()
        CashBuyUI.Open()
    end
    self.openCashBuyUI = function()
        SidebarUI.ToggleCashUI()
    end
    self.minimapBaseProps = {
        mapImageColor3 = MinimapService.mapImageColor3,
        mapImageId = self.props.mapImageId,
        mapWorldWidth = self.props.mapWorldWidth,
        mapWorldHeight = self.props.mapWorldHeight,
        mapWorldCenterX = self.props.mapWorldCenterX,
        mapWorldCenterY = self.props.mapWorldCenterY,
        mapImageWidth = self.props.mapImageWidth,
        mapImageHeight = self.props.mapImageHeight,
        worldPosition = MinimapService.mapWorldPosition,
        worldDirection = MinimapService.mapWorldDirection
    }
    self.minimapOnToggle = function()
        self:setState({
            minimapOpen = not self.state.minimapOpen
        })
    end
    self.megamapOnToggle = function()
        self:setState({
            megamapOpen = not self.state.megamapOpen
        })
    end

    if RunUtils.isMainWorld() then
        store:dispatch({
            type = "addMinimapLabels",
            labels = {
                {
                    title = "TOWN",
                    position = Vector3.new(621.013, 27.525, -1267.409)
                },
                {
                    title = "PRISON",
                    position = Vector3.new(-1315.371, 14.684, -1675.214)
                },
                {
                    title = "RISING CITY",
                    position = Vector3.new(26.525, 14.92, 1059.65)
                },
                {
                    title = "CRIME PORT",
                    position = Vector3.new(-73.605, 18.126, 2160.757)
                },
                {
                    title = "VOLCANO",
                    position = Vector3.new(1689.93, 190.023, -2051.053)
                },
                {
                    title = "CROWN CITY",
                    position = Vector3.new(1392.366, 12.478, -3692.399)
                },
                {
                    title = "TRADE PORT",
                    position = Vector3.new(2246.385, 20.366, -4131.75)
                }
            }
        })
    end

    self._maid:GiveTask(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then
            return
        end

        if ActionButtonKeybindService.matchesInput("map", input.KeyCode) and not self.state.hudHidden then
            self.megamapOnToggle()
        end
    end))

    function self.onSpawnSelectionSpawnPressed(p23)
        SpawnSelectionService.attemptSelect(p23.name)
        GameUtil.removeDeathLighting()
    end

    self.onSpawnSelectionShowSpawns = function()
        SpawnSelectionService.requestShowSpawns()
        GameUtil.removeDeathGui:Fire()
    end

    local t3 = {
        name = "showTooltips",
        title = "Show Tooltips",
        defaultValue = true,
        order = 52,
        type = gameSettingType.Checkbox,
        category = gameSettingCategory.Interface
    }

    GameSettingsService.add(t3)

    local function handleTooltips(value)
        store:dispatch({
            type = "setTooltipVisible",
            value = value
        })
    end

    store:dispatch({
        type = "setTooltipVisible",
        value = t3:getValue()
    })
    t3.onChanged:Connect(handleTooltips)
end

function App.render(self)
    local t4 = {}

    t4.Controls = createElement(Runtime, {
        enabled = self.state.controlsEnabled,
        color = self.state.teamColor
    })

    if self.state.isSmallScreen then
        t4.TopRight = createElement("Frame", {
            BackgroundTransparency = 1,
            Visible = not self.state.hudHidden,
            Size = UDim2.new(0.1, 0, 1, 0),
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 0)
        }, {
            Padding = createElement("UIPadding", {
                PaddingTop = UDim.new(0, 15)
            }),
            ListLayout = createElement("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Top,
                SortOrder = Enum.SortOrder.LayoutOrder,
                FillDirection = Enum.FillDirection.Vertical,
                Padding = UDim.new(0, 8)
            }),
            Bounty = createElement(Bounty, {
                displayOrder = 3,
                amount = self.state.bounty,
                enabled = self.state.bounty > 0
            }),
            SidebarMinimap = createElement(SidebarMinimapHolder, {
                displayOrder = 2,
                isTopbar = true,
                controlsEnabled = self.state.controlsEnabled,
                time = SidebarUI.time,
                minimapProps = Dictionary.merge(self.minimapBaseProps, {
                    mapScale = 6,
                    color = self.state.teamColor,
                    isSmallScreen = self.state.isSmallScreen,
                    open = self.state.minimapOpen and self.state.controlsEnabled,
                    onClick = self.megamapOnToggle,
                    onToggle = self.minimapOnToggle
                })
            })
        })
    else
        local buttonsProps = {
            BackgroundTransparency = 1,
            Visible = not self.state.hudHidden,
            Size = UDim2.new(1, 0, 0.4, 0)
        }
        local yScale = if self.state.isTouch then 0.6 else 0.8

        buttonsProps.Position = UDim2.new(0.002, 0, yScale, 0)
        buttonsProps.AnchorPoint = Vector2.new(0, 0.5)
        t4.Buttons = createElement("Frame", buttonsProps, {
            ListLayout = createElement("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = if self.state.isTouch then Enum.VerticalAlignment.Bottom else Enum.VerticalAlignment.Top,
                SortOrder = Enum.SortOrder.LayoutOrder,
                FillDirection = Enum.FillDirection.Vertical,
                Padding = UDim.new(0, 3)
            }),
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 0.4,
                DominantAxis = Enum.DominantAxis.Height
            }),
            Sidebar = createElement(SidebarHolder, {
                displayOrder = 1,
                color = self.state.teamColor,
                buttons = BigButtonService.active,
                size = UDim2.new(1, 0, 1, 0),
                anchorPoint = Vector2.new(0, 1),
                position = UDim2.new(0, 0, 0, 0)
            }),
            Cash = createElement(CashRodux, {
                enabled = true,
                displayOrder = 2,
                onPlusClick = self.openCashBuyUI
            }),
            SidebarMinimap = createElement(SidebarMinimapHolder, {
                displayOrder = 3,
                controlsEnabled = self.state.controlsEnabled,
                time = SidebarUI.time,
                minimapProps = Dictionary.merge(self.minimapBaseProps, {
                    mapScale = 6,
                    color = self.state.teamColor,
                    isSmallScreen = self.state.isSmallScreen,
                    open = self.state.minimapOpen and self.state.controlsEnabled,
                    onClick = self.megamapOnToggle,
                    onToggle = self.minimapOnToggle
                })
            }),
            Bounty = createElement(Bounty, {
                displayOrder = 4,
                amount = self.state.bounty,
                enabled = self.state.bounty > 0
            })
        })
    end

    t4.Minimap = createElement(
        BigMinimap,
        Dictionary.merge(self.minimapBaseProps, {
            open = true,
            displayOrder = 1,
            square = true,
            visible = self.state.megamapOpen and not self.state.hudHidden,
            size = UDim2.new(0.7, 0, 0.7, 0),
            position = UDim2.new(0.5, 0, 0.5, 0),
            anchorPoint = Vector2.new(0.5, 0.5),
            labels = self.state.minimapLabels,
            color = self.state.teamColor,
            onToggle = self.megamapOnToggle,
            isSmallScreen = self.state.isSmallScreen
        })
    )
    t4.TrackCountdown = createElement(CenterMessage, {
        text = TrackService.screenText
    })
    t4.LikePrompt = createElement(LikePromptRodux, {
        size = UDim2.fromScale(0.35, 0.5),
        anchorPoint = Vector2.new(0.5, 1),
        position = UDim2.fromScale(0.5, 0.8)
    })

    local tooltipProps = {}
    local yScale = if not self.state.isSmallScreen then 0.015 else 0.025

    tooltipProps.size = UDim2.fromScale(0.6, yScale)
    tooltipProps.anchorPoint = Vector2.new(0.5, 1)
    tooltipProps.position = if Utils.isSmallScreen() then UDim2.fromScale(0.5, 0.95) else UDim2.fromScale(0.5, 0.99)
    tooltipProps.visible = not self.state.inVehicle and self.state.controlsEnabled and not self.state.hudHidden
    t4.Tooltip = createElement(TooltipRodux, tooltipProps)

    if self.state.speedometerEnabled and not self.state.hudHidden then
        t4.Speedometer = createElement(Speedometer, {
            enabled = true,
            color = self.state.teamColor,
            distance = self._spdDistance,
            speed = self._spdSpeed,
            metric = if self.state.useKmh then "KMH" else "MPH",
            barRatio = VehicleUtils.spdBarRatio,
            accelRatio = self._spdAccelRatio,
            size = if self.state.isSmallScreen then UDim2.new(0.25, 0, 0.5, 0) else UDim2.new(0.2, 0, 0.5, 0),
            position = UDim2.new(0.5, 0, 0.89, 0),
            anchorPoint = Vector2.new(0.5, 1),
            locked = self.state.vehicleLocked,
            lockEnabled = self.state.speedometerLockEnabled,
            ejectEnabled = self.state.speedometerEjectEnabled,
            missilesEnabled = self.state.missilesEnabled,
            showMissileCount = self.state.showMissileCount,
            missileCount = self.state.missileCount,
            missileMax = self.state.missileMax,
            weaponLabel = self.state.weaponLabel,
            weaponCooldownStart = self.state.weaponCooldownStart,
            weaponCooldownEnd = self.state.weaponCooldownEnd,
            passengers = self.state.passengers,
            onClickBar = function()
                VehicleUtils.NitroShopVisible(true, true)
            end,
            onClickLock = function()
                VehicleUtils.toggleLocalLocked()
            end,
            onClickEjectName = function(p25)
                VehicleUtils.attemptPassengerEject(p25)
            end
        })
    end

    if self.state.cctvViewerEnabled then
        t4.CCTVViewer = createElement(Viewer, {
            distance = 96,
            aspectRatio = 1.7777777777777777,
            cameraTag = "CCTVCamera",
            fieldOfView = 70,
            size = UDim2.new(0.5, 0, 0.5, 0),
            position = UDim2.new(0.5, 0, 0.5, 0),
            expireDistance = self.state.cctvViewerExpireDistance,
            onClickClose = function()
                self:setState({
                    cctvViewerEnabled = false
                })
            end
        })
    end

    local v4 = self.state.devPanelCurrentPage == self.consoleRef:getValue()
    local v5 = self.state.isTouch and v4

    t4.DevPanel = createElement(TabContainer, {
        color = self.state.teamColor,
        visible = self.state.devPanelVisible,
        isSmallScreen = self.state.isSmallScreen,
        anchorPoint = if v5 then Vector2.new(0.5, 0) else Vector2.new(0.5, 0.5),
        position = if v5 then UDim2.new(0.5, 0, 0, GuiService:GetGuiInset().Y) else UDim2.new(0.5, 0, 0.5, 0),
        size = UDim2.new(0.5, 0, 0.5, 0),
        pages = {
            {
                title = "CONSOLE",
                tabColor = Color3.new(0, 0, 0),
                layoutOrder = 1,
                backgroundColor = Color3.fromRGB(17, 17, 17),
                backgroundTransparency = 0.4,
                [Roact.Ref] = self.consoleRef
            },
            {
                title = "SETTINGS",
                tabColor = Color3.new(0, 1, 0),
                layoutOrder = 2,
                backgroundColor = Color3.fromRGB(17, 17, 17),
                backgroundTransparency = 0.4,
                [Roact.Ref] = self.settingsRef,
                [Roact.Children] = createElement(require(ReplicatedStorage.GameSettings.UI.GameSettings), {
                    size = UDim2.new(1, 0, 1, 0),
                    color = self.state.teamColor,
                    active = self.state.devPanelVisible
                        and self.state.devPanelCurrentPage == self.settingsRef:getValue()
                })
            }
        },
        currentPage = self.state.devPanelCurrentPage,
        updatePage = function(devPanelCurrentPage)
            self:setState({
                devPanelCurrentPage = devPanelCurrentPage
            })
        end
    })
    t4.Garage = createElement(Garage, {
        size = not self.state.isSmallScreen and UDim2.new(0.65, 0, 0.66, 0) or UDim2.new(0.65, 0, 0.57, 0),
        anchorPoint = Vector2.new(0.5, 0.5),
        position = not self.state.isSmallScreen and UDim2.new(0.5, 0, 0.25, 0) or UDim2.new(0.5, 0, 0.35, 0),
        disabled = not self.state.garageVisible,
        onClickLeaveGarage = self.onClickLeaveGarage,
        onClickSpawnVehicle = self.onClickSpawnVehicle,
        onAttemptPurchaseVehicle = self.onAttemptPurchaseVehicle,
        getRemainingDebounce = self.getRemainingDebounce,
        attemptEquipItem = self.attemptEquipGarageItem,
        attemptBuyItem = self.attemptBuyGarageItem,
        attemptFavoriteItem = self.attemptFavoriteGarageItem,
        notify = self.notify,
        onRequestPremiumUpgrade = self.onRequestPremiumUpgrade,
        promptCashPurchase = self.garagePromptCashPurchase,
        colsPerRow = if not self.state.isSmallScreen then 6 else 5,
        rowsPerPage = if not self.state.isSmallScreen then 2.35 else 1.9,
        categoriesPerPage = if not self.state.isSmallScreen then 10 else 7,
        onDeleteSlot = self.onDeleteSlot
    })
    t4.CasinoKeypad = createElement(CasinoKeypad)
    t4.DamageIndicators = createElement(DamageIndicators, {
        size = UDim2.new(0.5, 0, 0.5, 0)
    })
    t4.Trade = createElement(Trade, {
        size = self.state.isSmallScreen and UDim2.new(0.75, 0, 0.75, 0) or UDim2.new(0.6, 0, 0.6, 0),
        position = self.state.isSmallScreen and UDim2.new(0.5, 0, 0.5, 0) or UDim2.new(0.5, 0, 0.55, 0)
    })
    t4.TradeInitiations = createElement(TradeInitiations, {
        size = UDim2.new(0.3333333333333333, 0, 0.3333333333333333, 0),
        position = if self.state.isSmallScreen then UDim2.new(0.5, 0, 0.6666666666666666, 0) else UDim2.new(1, 0, 0.7, 0),
        anchorPoint = if self.state.isSmallScreen then Vector2.new(0.5, 0.5) else Vector2.new(1, 0.5)
    })
    t4.TradeResult = createElement(TradeResult, {
        size = UDim2.new(0.25, 0, 0.25, 0),
        position = UDim2.new(0.5, 0, 0.3333333333333333, 0),
        anchorPoint = Vector2.new(0.5, 0.5)
    })
    t4.RewardSpinner = createElement(RewardSpinner, {
        size = UDim2.new(0.3333333333333333, 0, 0.25, 0),
        position = UDim2.new(0.5, 0, 0.03125, 0),
        anchorPoint = Vector2.new(0.5, 0)
    })
    t4.Safes = createElement(Safes, {
        size = UDim2.new(0.5, 0, 0.5, 0),
        position = UDim2.new(0.5, 0, 0.5, 0),
        anchorPoint = Vector2.new(0.5, 0.5)
    })
    t4.SpawnSelection = createElement(
        SpawnSelection,
        Dictionary.merge(self.minimapBaseProps, {
            visible = true,
            open = true,
            displayOrder = 1,
            square = true,
            size = UDim2.new(0.7, 0, 0.7, 0),
            position = UDim2.new(0.5, 0, 0.5, 0),
            anchorPoint = Vector2.new(0.5, 0.5),
            color = self.state.teamColor,
            isSmallScreen = self.state.isSmallScreen,
            duration = SpawnSelectionConsts.MAX_WAIT_TIME,
            onSpawnPressed = self.onSpawnSelectionSpawnPressed
        })
    )
    t4.ChooseSpawn = createElement(ChooseSpawn, {
        duration = Settings.Time.Respawn,
        size = UDim2.new(0.5, 0, 0.08, 0),
        position = UDim2.new(0.5, 0, 0.7, 0),
        onSelect = self.onSpawnSelectionShowSpawns
    })
    t4.OtherTradeServerListRodux = createElement(OtherTradeServerListRodux, {
        verticalPaddingRatio = 128,
        aspectRatio = 2,
        size = UDim2.fromScale(0.8, 0.7),
        position = UDim2.fromScale(0.5, 0.5),
        anchorPoint = Vector2.new(0.5, 0.5)
    })

    return Roact.createElement(RoactRodux.StoreProvider, {
        store = store
    }, { Roact.createFragment(t4) })
end

function App.didMount(self)
    task.delay(1, function()
        Players.LocalPlayer.PlayerGui.AppUI.DevPanel.ZIndex = 1000
    end)
    self._maid:GivePromise(CmdrExtSystem.promiseCmdr():andThen(function(cmdr, cmdrFrame)
        self.cmdr = cmdr
        self.cmdrFrame = cmdrFrame
        cmdrFrame.Parent = self.consoleRef.current
        cmdr:SetEnabled(true)
        self._maid:GiveTask(function()
            cmdr:SetEnabled(false)
        end)
        self._maid:GiveTask(function()
            cmdrFrame.Parent = Players.LocalPlayer
        end)

        if self.state.devPanelVisible and self.state.devPanelCurrentPage == self.consoleRef:getValue() then
            cmdr:Show()
        else
            cmdr:Hide()
        end

        self._maid:GiveTask(UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.Backquote then
                if not gameProcessed or self.state.devPanelVisible then
                    self:setState({
                        devPanelVisible = not self.state.devPanelVisible,
                        devPanelCurrentPage = self.consoleRef:getValue()
                    })
                end
            end
        end))
        self._maid:GiveTask(RxInstanceUtils.observeOneChildNamed(ReplicatedStorage, "OpenCmdrMenu", function(openCmdrMenu)
            openCmdrMenu.OnClientEvent:Connect(function()
                self:setState({
                    devPanelVisible = true,
                    devPanelCurrentPage = self.consoleRef:getValue()
                })
            end)
        end))
    end))
end

function App.didUpdate(self, _, prevState)
    if self.state.devPanelVisible ~= prevState.devPanelVisible
        or self.state.devPanelCurrentPage ~= prevState.devPanelCurrentPage then
        if self.state.devPanelVisible and self.state.devPanelCurrentPage == self.consoleRef:getValue() then
            if self.cmdr then
                self.cmdr:Show()
            end
        elseif self.cmdr then
            if self.cmdrFrame and self.cmdrFrame.Visible == true then
                self.cmdr:Hide()
            end

            if self.cmdrFrame then
                for _, child in self.cmdrFrame:GetChildren() do
                    if child:IsA("TextBox") and child:IsFocused() then
                        child:ReleaseFocus()
                    end
                end
            end
        end
    end

    local garageVisible = self.state.garageVisible or self.state.garageConfirmOpen

    if garageVisible ~= (prevState.garageVisible or prevState.garageConfirmOpen) then
        local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

        if LocalVehiclePacket then
            LocalVehiclePacket.LockMovement = garageVisible
        end

        if garageVisible then
            ActionButtonService.hide()
            ChatUtils.setEnabled(false)
        else
            ActionButtonService.show()
            ChatUtils.setEnabled(true)
        end
    end
end

function App.willUnmount(self)
    self._maid:DoCleaning()
end

local element = createElement("ScreenGui", {
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ClipToDeviceSafeArea = false,
    DisplayOrder = 8,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, { createElement(App) })

Roact.mount(element, Players.LocalPlayer.PlayerGui, "AppUI")
RxInstanceUtils.observeOneChildNamed(Players.LocalPlayer.PlayerGui, "TouchGui", function(touchGui, maid)
    maid:GiveTask(RxInstanceUtils.observeOneChildNamed(touchGui, "TouchControlFrame", function(touchControlFrame, maid)
        maid:GiveTask(RxInstanceUtils.observeOneChildNamed(touchControlFrame, "JumpButton", function(jumpButton)
            task.defer(jumpButton.Destroy, jumpButton)
        end))
    end))
end)
