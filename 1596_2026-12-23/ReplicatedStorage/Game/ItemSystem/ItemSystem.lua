local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local DefaultActions = require(ReplicatedStorage.Game.DefaultActions)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local Signal = require(ReplicatedStorage.Std.Signal)
local Interval = require(ReplicatedStorage.Std.Interval)
local Audio = require(ReplicatedStorage.Std.Audio)
local JetPack = require(ReplicatedStorage.Game.JetPack.JetPack)
local CharacterUtil = require(ReplicatedStorage.Game.CharacterUtil)
local Falling = require(ReplicatedStorage.Game.Falling)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local CharacterBinder = require(ReplicatedStorage.App.CharacterBinder)
local ItemDataUtils = require(ReplicatedStorage.App.ItemDataUtils)
local InventoryItemOwnerBinder = require(ReplicatedStorage.Inventory.InventoryItemOwnerBinder)
local InventoryItemUtils = require(ReplicatedStorage.Inventory.InventoryItemUtils)
local InventoryItemSystem = require(ReplicatedStorage.Inventory.InventoryItemSystem)
local InventoryItemBinder = require(ReplicatedStorage.Inventory.InventoryItemBinder)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local RegionUtils = require(ReplicatedStorage.Std.Region.RegionUtils)
local Event
local t1 = {}
local t2 = {}
local t3 = {}
local ItemSystem = {}

ItemSystem.OnLocalItemEquipped = Signal.new()
ItemSystem.OnLocalItemUnequipped = Signal.new()
ItemSystem.onItemEquipped = Signal.new()

function ItemSystem.Init(p1)
    Event = p1.Event

    local em = p1.em

    function em.tmkpa9g5(p2, userInputType, keyCode)
        local Equipped = ItemSystem.GetEquipped(p2)

        if Equipped ~= nil then
            local t4 = {
                UserInputType = userInputType,
                KeyCode = keyCode
            }

            Equipped:InputBegan(t4, false)
        end
    end

    function em.q5hytxet(p3, userInputType, keyCode)
        local Equipped = ItemSystem.GetEquipped(p3)

        if Equipped ~= nil then
            local t5 = {
                UserInputType = userInputType,
                KeyCode = keyCode
            }

            Equipped:InputEnded(t5, false)
        end
    end

    InventoryItemSystem.addEquipCondition(function()
        return not t2[LocalPlayer]
    end)
    InventoryItemSystem.addEquipCondition(function()
        if CharacterUtil.IsCrawling or Falling.IsRagdolling() or JetPack.IsFlying() then
            return false
        end

        local humanoid = PlayerUtils.getHumanoid(LocalPlayer)

        if not humanoid or humanoid.Health <= 0.001 then
            return false
        end

        return true
    end)
    InventoryItemSystem.addEquipCondition(function()
        local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()
        local now = tick()

        if LocalVehiclePacket then
            local v1 = false

            if now - VehicleUtils.LastVehicleExit > 0.1 then
                local Seat = LocalVehiclePacket.Seat

                if Seat:FindFirstChild("Lean") or Seat:FindFirstChild("Items") then
                    v1 = true
                end
            end

            if not v1 then
                return false
            end
        end

        return true
    end)

    local function handleEquipped(character)
        if t2[character:GetOwner()] then
            ItemSystem._unequip(character:GetOwner())
            warn("An item was already equipped, choosing newer server state.")
        end

        local v2 = ItemSystem._equip(character:GetOwner(), character.obj)

        if v2.SetLeaning then
            local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

            if LocalVehiclePacket then
                local Seat = LocalVehiclePacket.Seat

                if Seat:FindFirstChild("Lean") then
                    local v3 = LocalVehiclePacket.Model:FindFirstChild("Engine").CFrame:PointToObjectSpace(Seat.Position).X > 0

                    v2:SetLeaning(true, v3)
                end
            end
        end

        if v2.Model then
            local Character = character:GetOwner().Character
            local ModelParent = v2.Model.Parent

            local function updateParent()
                if not v2.Model then
                    return
                end

                if Character.Parent then
                    v2.Model.Parent = ModelParent
                else
                    v2.Model.Parent = nil
                end
            end

            if v2.Model then
                if Character.Parent then
                    v2.Model.Parent = ModelParent
                else
                    v2.Model.Parent = nil
                end
            end

            character._maid.listenParent = Character.AncestryChanged:Connect(updateParent)
        end

        if not InventoryItemUtils.getLocked(character.obj) then
            Audio.ObjectLocal(v2.RootPart, 690572276, {
                Volume = 0.8
            })
        end
    end

    local function updateCharacter(character)
        local maid = character.maid
        local obj = character.obj

        maid:GiveTask(InventoryItemSystem.onInventoryItemEquipped:Connect(function(character)
            if character:GetOwner().Character == obj then
                handleEquipped(character)
            end
        end))

        for _, v4 in InventoryItemSystem.getEquipped() do
            if v4:GetOwner().Character == obj then
                handleEquipped(v4)
            end
        end
    end

    for _, character in CharacterBinder:GetAll() do
        updateCharacter(character)
    end

    CharacterBinder:GetClassAddedSignal():Connect(updateCharacter)
    InventoryItemSystem.onInventoryItemEquipped:Connect(function(character)
        local Owner = character:GetOwner()

        if typeof(Owner) == "table" and getmetatable(Owner) == InventoryItemOwnerBinder:GetConstructor() then
            if Owner.Character then
                handleEquipped(character)
            end

            character._maid:GiveTask(Owner._onCharacterChanged:Connect(function()
                if Owner.Character then
                    handleEquipped(character)
                end
            end))
        end
    end)

    local function handleUnequippedRaw(player, equipped)
        t3[player] = equipped
        task.delay(1, function()
            if t3[player] == equipped then
                t3[player] = nil
            end
        end)

        if equipped.IsLeaning then
            equipped:SetLeaning(false)
        end

        ItemSystem._unequip(player)
    end

    local function clearUnknownOwners()
        for player, value in t2 do
            local Character = player.Character

            if not (Character and Character.PrimaryPart) or not Character.PrimaryPart:IsDescendantOf(workspace) then
                handleUnequippedRaw(player, value)
            end
        end
    end

    Interval.every(1):Connect(clearUnknownOwners)

    local function handleUnequipped(character)
        local name = InventoryItemUtils.getName(character.obj)
        local Owner = character:GetOwner()

        if Owner then
            local Equipped = ItemSystem.GetEquipped(Owner)

            if Equipped and Equipped.__ClassName == name then
                handleUnequippedRaw(Owner, Equipped)
            end
        else
            clearUnknownOwners()
        end
    end

    InventoryItemSystem.onInventoryItemUnequipped:Connect(handleUnequipped)

    local priority = DefaultActions.crawlButton.priority
    local priority2 = DefaultActions.sprintButton.priority

    ItemSystem.OnLocalItemEquipped:Connect(function(p4)
        local Maid = p4.Maid

        if p4.ShootBegin then
            local ShootActionButtonConfig = p4.ShootActionButtonConfig or {}

            Maid:GiveTask(ActionButtonService.add({
                noSink = true,
                image = "rbxassetid://4939736393",
                name = ShootActionButtonConfig.name or "shoot",
                primary = ShootActionButtonConfig.primary == nil or ShootActionButtonConfig.primary,
                priority = if ShootActionButtonConfig.priority ~= nil then ShootActionButtonConfig.priority else 1050,
                saturateTo = if ShootActionButtonConfig.saturateTo ~= nil then ShootActionButtonConfig.saturateTo else 0,
                keyCodes = ShootActionButtonConfig.keyCodes,
                onPressed = function()
                    p4:InputBegan({
                        UserInputType = Enum.UserInputType.MouseButton1
                    })
                end,
                onReleased = function()
                    if p4.InputEnded then
                        p4:InputEnded({
                            UserInputType = Enum.UserInputType.MouseButton1
                        })
                    end
                end
            }))
        end

        if p4.Reload then
            Maid:GiveTask(ActionButtonService.add({
                name = "reload",
                priority = 750,
                image = "rbxassetid://4939737424",
                keyCodes = { Enum.KeyCode.R, Enum.KeyCode.ButtonX },
                onPressed = function()
                    p4:InputBegan({
                        FlagReload = true
                    })
                end
            }))
        end

        local ScopeBegin = p4.ScopeBegin and typeof(p4.ScopeBegin) == "function"

        if ScopeBegin then
            Maid:GiveTask(ActionButtonService.add({
                name = "scope",
                priority = 975,
                image = "rbxassetid://4939736720",
                touchIsToggle = true,
                noSink = true,
                keyCodes = { Enum.KeyCode.Q, Enum.KeyCode.ButtonL2 },
                onPressed = function()
                    p4:InputBegan({
                        UserInputType = Enum.UserInputType.MouseButton2
                    })
                end,
                onReleased = function()
                    if p4.InputEnded then
                        p4:InputEnded({
                            UserInputType = Enum.UserInputType.MouseButton2
                        })
                    end
                end
            }))
        end

        if p4.ApplySkin and typeof(p4.ApplySkin) == "function" then
            local flagToggleSkins = false

            local function checkFlagToggleSkins()
                local rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)

                if not rootPart then
                    return
                end

                local flagToggleSkins2 = false

                for _, gunSkinUIRegion in CollectionService:GetTagged("GunSkinUIRegion") do
                    if RegionUtils.isPointInPart(gunSkinUIRegion, rootPart.Position) then
                        flagToggleSkins2 = true
                        break
                    end
                end

                if flagToggleSkins2 ~= flagToggleSkins then
                    p4:InputBegan({
                        FlagToggleSkins = flagToggleSkins2
                    })
                    flagToggleSkins = flagToggleSkins2
                end
            end

            Maid:GiveTask(Interval.every(0.1):Connect(function()
                checkFlagToggleSkins()
            end))
            checkFlagToggleSkins()
        end

        if not ScopeBegin then
            ActionButtonService.setButtonPriority(DefaultActions.crawlButton, 900)
            ActionButtonService.setButtonPriority(DefaultActions.sprintButton, 950)
            Maid:GiveTask(function()
                ActionButtonService.setButtonPriority(DefaultActions.crawlButton, priority)
                ActionButtonService.setButtonPriority(DefaultActions.sprintButton, priority2)
            end)
        end

        local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

        if LocalVehiclePacket == nil or LocalVehiclePacket.Passenger then
            ActionButtonService.setButtonEnabled(DefaultActions.radioButton, false)
            Maid:GiveTask(function()
                ActionButtonService.setButtonEnabled(DefaultActions.radioButton, true)
            end)
        end
    end)
    InventoryItemBinder:GetClassAddedSignal():Connect(function(inventoryItem)
        inventoryItem._maid:GiveTask(inventoryItem.onAttemptDrop:Connect(function()
            if inventoryItem:GetOwner() ~= Players.LocalPlayer then
                return
            end

            -- decoded: "cjsz40ye"
            Event:FireServer("c" .. ("bsjrc"):sub(2, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("vmy04zew"):sub(3, 6):reverse():reverse():reverse() .. "" .. "e")
        end))
    end)
end

function ItemSystem.Register(p5)
    assert(p5.__ClassName)
    assert(t1[p5.__ClassName] == nil)
    t1[p5.__ClassName] = p5
end

function ItemSystem.GetConfig(p6)
    return ItemDataUtils.getConfig(p6)
end

function ItemSystem.GetEquipped(p7)
    return t2[p7]
end

function ItemSystem.GetLocalEquipped()
    return ItemSystem.GetEquipped(LocalPlayer)
end

function ItemSystem._equip(player, inventoryItemValue)
    assert(player, "missing player")
    assert(inventoryItemValue, "missing inventoryItemValue")

    local name = InventoryItemUtils.getName(inventoryItemValue)
    local v5 = t1[if InventoryItemUtils.getAttr(inventoryItemValue, "CustomItem") == true then "Custom" else name]

    if not v5 then
        error(("No module for item: %s"):format(name))
    end

    local v6 = v5.new(player, inventoryItemValue, t3[player])

    if v6.Local then
        v6.Maid:GiveTask(UserInputService.InputBegan:Connect(function(input, gameProcessed)
            v6:InputBegan(input, gameProcessed)
        end))
        v6.Maid:GiveTask(UserInputService.InputEnded:Connect(function(...)
            v6:InputEnded(...)
        end))

        if v6.ShootBegin == nil then
            v6.Maid:GiveTask(UserInputService.TouchStarted:connect(function(p8, p9)
                if p9 then
                    return false
                end

                v6:InputBegan({
                    UserInputType = Enum.UserInputType.MouseButton1,
                    Position = p8.Position
                })
            end))
            v6.Maid:GiveTask(UserInputService.TouchEnded:connect(function(hit, p10)
                if p10 then
                    return false
                end

                v6:InputEnded({
                    UserInputType = Enum.UserInputType.MouseButton1,
                    Position = hit.Position
                })
            end))
        end

        v6.BroadcastInputBegan = function(_, input)
            assert(input ~= nil)
            -- decoded: "tmkpa9g5"
            Event:FireServer(
                "t" .. ("bvnapkmyumo"):sub(4, 7):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("kg9q"):sub(2, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "5",
                input.UserInputType,
                input.KeyCode
            )
        end
        v6.BroadcastInputEnded = function(_, input)
            assert(input ~= nil)
            -- decoded: "q5hytxet"
            Event:FireServer(
                "q" .. ("z5fi5h"):sub(5, 5):reverse():reverse():reverse() .. "" .. "" .. ("erhcqzn"):sub(3, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("hohtyk"):sub(4, 5):reverse():reverse():reverse() .. "" .. "" .. ("m6xfcfk"):sub(3, 3):reverse():reverse():reverse() .. "" .. "" .. ("yevy3"):sub(2, 2):reverse():reverse():reverse() .. "" .. "t",
                input.UserInputType,
                input.KeyCode
            )
        end
    end

    t2[player] = v6

    if v6.Local then
        for _, value in ipairs(UserInputService:GetKeysPressed()) do
            v6:InputBegan(value)
        end

        for _, value in ipairs(UserInputService:GetMouseButtonsPressed()) do
            if value.UserInputType ~= Enum.UserInputType.MouseButton1 then
                v6:InputBegan(value)
            end
        end
    end

    if v6.Local then
        ItemSystem.OnLocalItemEquipped:Fire(v6)
    end

    ItemSystem.onItemEquipped:Fire(v6)

    return v6
end

function ItemSystem._unequip(player)
    assert(player, "missing player")

    local v7 = t2[player]

    if not v7 then
        return false
    end

    v7:Destroy()
    t2[player] = nil

    if v7.Local then
        ItemSystem.OnLocalItemUnequipped:Fire()
    end

    return true
end

return ItemSystem
