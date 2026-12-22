local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HapticEffect = require(ReplicatedStorage.App.HapticEffect)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local Interval = require(ReplicatedStorage.Std.Interval)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local Promise = require(ReplicatedStorage.Std.Promise)
require(ReplicatedStorage.Std.Binder)
local Maid = require(ReplicatedStorage.Std.Maid)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local Settings = require(ReplicatedStorage.Resource.Settings)
local GamepassSystem = require(ReplicatedStorage.Gamepass.GamepassSystem)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local HumanoidUnloadConsts = require(ReplicatedStorage.HumanoidUnload.HumanoidUnloadConsts)
local ChatUtils = require(ReplicatedStorage.Chat.ChatUtils)
local EzUtils = require(ReplicatedStorage.EzUi.EzUtils)
local WorldMarkerGroup = require(ReplicatedStorage.Game.WorldMarker.WorldMarkerGroup)
local WorldMarkerSystem = require(ReplicatedStorage.Game.WorldMarker.WorldMarkerSystem)
local WorldMarker = require(ReplicatedStorage.Game.WorldMarker.WorldMarker)
local MinimapService = require(ReplicatedStorage.App.MinimapService)
local HudVisibility = require(ReplicatedStorage.App.HudVisibility)

Maid.new():GiveTask(RunService.Heartbeat:Connect(function()
    local rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)

    if rootPart then
        MinimapService.mapUpdateWorldPosition(rootPart.Position)
        MinimapService.mapUpdateWorldDirection(rootPart.CFrame.LookVector)
    end
end))

require(ReplicatedStorage.HumanoidUnload.HumanoidUnloadService)

local function getColorFromTeam(team)
    if team == Settings.Team.Police then
        return Settings.TeamColor[Settings.EnumTeam.Police]
    end

    return Settings.TeamColor[Settings.EnumTeam.Criminal]
end

CharacterUtils.observeLocalCharacterAdded(function(character, maid)
    local Humanoid = character:FindFirstChild("Humanoid")
    local Health = Humanoid.Health

    maid:GiveTask(Humanoid:GetPropertyChangedSignal("Health"):Connect(function()
        if Humanoid.Health <= 0 then
            HapticEffect.basic(1, 1)
        elseif Humanoid.Health < Health then
            HapticEffect.basic(1, 0.2)
        end

        Health = Humanoid.Health
    end))
end)
CharacterUtils.observeCharacterAdded(function(character, maid)
    local Humanoid = character:FindFirstChild("Humanoid")

    assert(Humanoid)

    local Player = Players:GetPlayerFromCharacter(character)

    if Player == Players.LocalPlayer then
        return
    end

    local t1 = {}

    t1.name = Player.Name
    t1.flash = false

    local t2 = {
        RxInstanceUtils.waitForChild(Player, "TeamValue", 5),
        RxInstanceUtils.waitForChild(Players.LocalPlayer, "TeamValue", 5)
    }

    maid:GivePromise(Promise.all(t2):andThen(function(p1)
        local v1 = p1[1]
        local v2 = p1[2]

        t1.color, t1.updateColor = Roact.createBinding(if v1.Value == Settings.Team.Police then Settings.TeamColor[Settings.EnumTeam.Police] else Settings.TeamColor[Settings.EnumTeam.Criminal])

        local function updateFlash()
            t1.flash = v2.Value ~= v1.Value or Players.LocalPlayer:GetAttribute("DisablePlayerMarkers") == true
        end

        maid:GiveTask(v1.Changed:Connect(function(p2)
            t1.updateColor(if p2 == Settings.Team.Police then Settings.TeamColor[Settings.EnumTeam.Police] else Settings.TeamColor[Settings.EnumTeam.Criminal])
            t1.flash = v2.Value ~= v1.Value or Players.LocalPlayer:GetAttribute("DisablePlayerMarkers") == true
        end))
        maid:GiveTask(v2.Changed:Connect(function()
            t1.flash = v2.Value ~= v1.Value or Players.LocalPlayer:GetAttribute("DisablePlayerMarkers") == true
        end))
        maid:GiveTask(Players.LocalPlayer:GetAttributeChangedSignal("DisablePlayerMarkers"):Connect(function()
            t1.flash = v2.Value ~= v1.Value or Players.LocalPlayer:GetAttribute("DisablePlayerMarkers") == true
        end))
        t1.flash = v2.Value ~= v1.Value or Players.LocalPlayer:GetAttribute("DisablePlayerMarkers") == true
        maid:GiveTask(MinimapService.add(t1))
    end))
    maid:GiveTask(RxInstanceUtils.observeOneChildNamed(character, "HumanoidRootPart", function(part, maid)
        t1.part = part
        maid:GiveTask(function()
            t1.part = nil
        end)
    end))
    maid:GiveTask(Interval.every(0.1):Connect(function()
        local serverPositionObj = Humanoid:FindFirstChild(HumanoidUnloadConsts.SERVER_POSITION_OBJ_NAME)

        if t1._position and not t1.part and serverPositionObj then
            local value = t1._position:getValue()
            local Value = serverPositionObj.Value
            local v3 = value:Lerp(Value, 0.3333333333333333)

            t1._updatePosition(v3)
        end
    end))
end)

local store = require(ReplicatedStorage.App.store)
local PrivateServerUtils = require(ReplicatedStorage.PrivateServer.PrivateServerUtils)

store:dispatch({
    type = "setPremium",
    premium = GamepassSystem.DoesPlayerOwn(GamepassUtils.EnumGamepass.PremiumGarage)
        or PrivateServerUtils.getIsBattleServer()
})
GamepassSystem.GetGamepassOwnedSignal(GamepassUtils.EnumGamepass.PremiumGarage):Connect(function()
    store:dispatch({
        type = "setPremium",
        premium = true
    })
end)

for _, enumItem in GamepassUtils.EnumGamepass:GetEnumItems() do
    local gamepassEnum = GamepassUtils.EnumGamepass[enumItem]

    store:dispatch({
        type = "setGamepassOwned",
        gamepassEnum = gamepassEnum,
        gamepassOwned = GamepassSystem.DoesPlayerOwn(gamepassEnum)
    })
    GamepassSystem.GetGamepassOwnedSignal(gamepassEnum):Connect(function()
        store:dispatch({
            type = "setGamepassOwned",
            gamepassEnum = gamepassEnum,
            gamepassOwned = GamepassSystem.DoesPlayerOwn(gamepassEnum)
        })
    end)
end

local maid = Maid.new()
local worldMarkerGroup = WorldMarkerGroup.new()

WorldMarkerSystem.addGroup(worldMarkerGroup)

local function setWaypoint(minimapWaypoint)
    maid:DoCleaning()

    if minimapWaypoint then
        local position = minimapWaypoint.position
        local part = minimapWaypoint.part
        local minDist = minimapWaypoint.minDist
        local clone = if not minimapWaypoint.noMarkerModel then ReplicatedStorage.App.Res:FindFirstChild("WaypointMarker"):Clone() else nil
        local Attachment = Instance.new("Attachment")

        local function moveTo(p3)
            position = p3

            if clone then
                clone:PivotTo(CFrame.new(position))
            else
                Attachment.WorldPosition = position
            end
        end

        if clone then
            Attachment.Parent = clone.PrimaryPart
        else
            Attachment.Parent = workspace.Terrain
            maid:GiveTask(Attachment)
        end

        if position then
            if clone then
                clone:PivotTo(CFrame.new(position))
            else
                Attachment.WorldPosition = position
            end
        elseif part then
            position = part.Position

            if clone then
                clone:PivotTo(CFrame.new(position))
            else
                Attachment.WorldPosition = position
            end

            maid:GiveTask(Interval.every(0.5):Connect(function()
                if part and part:IsDescendantOf(workspace) then
                    position = part.Position

                    if clone then
                        clone:PivotTo(CFrame.new(position))
                    else
                        Attachment.WorldPosition = position
                    end
                else
                    store:dispatch({
                        type = "removeWaypointByName",
                        name = minimapWaypoint.name
                    })
                end
            end))
        end

        if clone then
            clone.Parent = workspace
            maid:GiveTask(RunService.Heartbeat:Connect(function()
                local v5 = os.clock() % 6.283185307179586

                clone.Arrow.CFrame = clone.ArrowRoot.CFrame * CFrame.Angles(0, v5, 0)
            end))
            maid:GiveTask(clone)
        end

        local clone2 = ReplicatedStorage.App.Res:FindFirstChild("SlowArrowBeam"):Clone()

        clone2.Attachment0 = Attachment
        clone2.Parent = clone or workspace.Terrain
        maid:GiveTask(clone2)

        local worldMarker = WorldMarker.new()

        worldMarker:SetScreenGui(WorldMarkerSystem.gui)

        if position then
            worldMarker:SetPosition(position)
        elseif part then
            worldMarker:SetAdornee(part)
        end

        worldMarker:SetIcon(5920742944)
        worldMarker.FrameInner.ImageColor3 = Color3.fromRGB(255, 108, 98)
        worldMarkerGroup:Add(worldMarker)
        maid:GiveTask(function()
            worldMarkerGroup:Remove(worldMarker)
            worldMarker:Destroy()
        end)
        store:dispatch({
            type = "addMinimapLabel",
            imageId = 5920742944,
            scale = 1.5,
            title = minimapWaypoint.name .. "_",
            position = worldMarker:GetPosition(),
            markerColor = worldMarker.FrameInner.ImageColor3
        })
        worldMarker._maid:GiveTask(function()
            store:dispatch({
                type = "removeMinimapLabel",
                title = minimapWaypoint.name .. "_"
            })
        end)

        local function update()
            local rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)

            if rootPart then
                clone2.Attachment1 = rootPart:FindFirstChildOfClass("Attachment")

                if ((Attachment.WorldPosition - rootPart.Position) * Vector3.new(1, 0, 1)).Magnitude < minDist then
                    store:dispatch({
                        type = "removeWaypointByName",
                        name = minimapWaypoint.name
                    })
                end
            end
        end

        update()
        maid:GiveTask(Interval.every(1):Connect(update))

        local v4

        if minimapWaypoint.message then
            local function getComponent()
                local isSmallScreen = EzUtils.isSmallScreen()
                local props = {
                    ResetOnSpawn = false,
                    IgnoreGuiInset = true,
                    Enabled = not HudVisibility.isHidden(),
                    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
                }
                local children = {}
                local messageProps = {
                    LayoutOrder = 1,
                    BackgroundTransparency = 1
                }
                local yScale = if not isSmallScreen then 0.045 else 0.07500000000000001

                messageProps.Size = UDim2.fromScale(0.6, yScale)
                messageProps.AnchorPoint = Vector2.new(0.5, 1)
                messageProps.Position = UDim2.fromScale(0.5, 0.75)
                children.Message = createElement("Frame", messageProps, {
                    Text = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        TextScaled = true,
                        Size = UDim2.fromScale(1, 1),
                        Position = UDim2.fromScale(0.5, 0.5),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Font = Enum.Font.FredokaOne,
                        Text = minimapWaypoint.message,
                        TextColor3 = Color3.new(0.95, 0.05, 0.05)
                    }, {
                        Stroke = createElement("UIStroke", {
                            Thickness = 1,
                            Transparency = 0.2,
                            Color = Color3.new(0.1, 0.1, 0.1)
                        })
                    })
                })

                return createElement("ScreenGui", props, children)
            end

            local WaypointGui = Roact.mount(getComponent(), Players.LocalPlayer.PlayerGui, "WaypointGui")

            maid:GiveTask(function()
                Roact.unmount(WaypointGui)
            end)
            v4 = function()
                Roact.update(WaypointGui, getComponent())
            end
        end

        local function applyHudVisibility(newState: boolean)
            clone2.Enabled = not newState

            if clone then
                clone.Parent = if newState then nil else workspace
            end

            if v4 then
                v4()
            end
        end

        if HudVisibility.isHidden() then
            clone2.Enabled = false

            if clone then
                clone.Parent = nil
            end

            if v4 then
                v4()
            end
        end

        maid:GiveTask(HudVisibility.changed:Connect(applyHudVisibility))
    end
end

store.changed:connect(function(newState, oldState)
    if newState.minimapWaypoints ~= oldState.minimapWaypoints then
        local minimapWaypoints = newState.minimapWaypoints
        local minimapWaypoint = minimapWaypoints[#minimapWaypoints]

        setWaypoint(minimapWaypoint)
    elseif newState.otherTradeServerListConfig ~= oldState.otherTradeServerListConfig then
        if newState.otherTradeServerListConfig.visible then
            ChatUtils.setEnabled(false)
        else
            ChatUtils.setEnabled(true)
        end
    end
end)

if RunUtils.isTradeWorld() then
    require(ReplicatedStorage.App.TradeWorldApp).init()
end
