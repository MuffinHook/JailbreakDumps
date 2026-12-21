local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WorldMarker = require(ReplicatedStorage.Game.WorldMarker.WorldMarker)
local WorldMarkerGroup = require(ReplicatedStorage.Game.WorldMarker.WorldMarkerGroup)
local WorldMarkerSystem = require(ReplicatedStorage.Game.WorldMarker.WorldMarkerSystem)
local GameUtil = require(ReplicatedStorage.Game.GameUtil)
local Enumer = require(ReplicatedStorage.Std.Enumer)
local GameSettingsService = require(ReplicatedStorage.GameSettings.GameSettingsService)
local gameSettingType = require(ReplicatedStorage.GameSettings.gameSettingType)
local gameSettingCategory = require(ReplicatedStorage.GameSettings.gameSettingCategory)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local Settings = require(ReplicatedStorage.Resource.Settings)
local Players = game:GetService("Players")
local FriendsService = require(ReplicatedStorage.Friends.FriendsService)
local HumanoidUnloadConsts = require(ReplicatedStorage.HumanoidUnload.HumanoidUnloadConsts)
local t1 = { 4, { 24, 0 }, { (1/0), 8 } }
local v1 = Enumer({ "Police", "Criminal", "Friend", "Spotted" })
local t2 = {
    [v1.Police] = Color3.fromRGB(84, 215, 253),
    [v1.Criminal] = Color3.fromRGB(253, 148, 81),
    [v1.Friend] = Color3.fromRGB(240, 240, 240),
    [v1.Spotted] = Color3.fromRGB(220, 220, 10)
}
local PlayerMarkerSystem = {}

PlayerMarkerSystem._mapPlayerIdPlayerMarker = {}
PlayerMarkerSystem._playerMarkerGroup = nil
PlayerMarkerSystem._setting = nil

function PlayerMarkerSystem.init()
    local worldMarkerGroup = WorldMarkerGroup.new()

    WorldMarkerSystem.addGroup(worldMarkerGroup)
    PlayerMarkerSystem._playerMarkerGroup = worldMarkerGroup
    RxInstanceUtils.observeChildren(Players, PlayerMarkerSystem._rxChildAdded)
    RunService.Heartbeat:Connect(PlayerMarkerSystem._draw)

    local setting = {
        name = "playerMarkers",
        title = "Player Markers",
        defaultValue = true,
        order = 42,
        type = gameSettingType.Checkbox,
        category = gameSettingCategory.Markers
    }

    PlayerMarkerSystem._setting = setting
    GameSettingsService.add(setting)
    PlayerMarkerSystem.updateEnabled()
    setting.onChanged:Connect(PlayerMarkerSystem.updateEnabled)
    Players.LocalPlayer:GetAttributeChangedSignal("DisablePlayerMarkers"):Connect(PlayerMarkerSystem.updateEnabled)
end

function PlayerMarkerSystem.updateEnabled()
    local enabled = PlayerMarkerSystem._setting:getValue()
        and Players.LocalPlayer:GetAttribute("DisablePlayerMarkers") ~= true

    PlayerMarkerSystem._playerMarkerGroup:SetEnabled(enabled)
end

function PlayerMarkerSystem._draw()
    debug.profilebegin("PlayerMarker draw")

    for _, value in pairs(PlayerMarkerSystem._mapPlayerIdPlayerMarker) do
        local _player = value._player

        if _player then
            local Character = _player.Character

            if Character then
                local Humanoid = Character:FindFirstChild("Humanoid")
                local PrimaryPart = Character.PrimaryPart
                local _worldMarker = value._worldMarker

                if PrimaryPart then
                    local PrimaryPartPosition = PrimaryPart.Position

                    _worldMarker:SetPosition(PrimaryPartPosition)
                elseif Humanoid then
                    local serverPositionObj = Humanoid:FindFirstChild(HumanoidUnloadConsts.SERVER_POSITION_OBJ_NAME)

                    if serverPositionObj then
                        local Value = serverPositionObj.Value

                        _worldMarker:SetPosition(((value._worldMarker:GetPosition() or Value):Lerp(Value, 0.3333333333333333)))
                    end
                end
            end
        end
    end

    debug.profileend()
end

function PlayerMarkerSystem._rxChildAdded(player, maid)
    assert(player:IsA("Player"))

    if player == Players.LocalPlayer then
        return
    end

    maid:GiveTask(RxInstanceUtils.observeOneChildNamed(player, "TeamValue", function(teamValue, maid)
        local function update()
            local v2 = if GameUtil.Team == Settings.EnumTeam.Police then Settings.EnumTeam.Police else Settings.EnumTeam.Criminal
            local v3 = if teamValue.Value == Settings.Team.Police then Settings.EnumTeam.Police else Settings.EnumTeam.Criminal
            local v4 = if v3 == v2 then if v3 == Settings.EnumTeam.Police then v1.Police else v1.Criminal else nil

            if FriendsService.getIsFriendsWith(Players.LocalPlayer, player.UserId, true) and v3 == v2 then
                v4 = v1.Friend
            end

            if player:GetAttribute("CCTVSpotted") == true then
                v4 = v1.Spotted
            end

            if v4 then
                local imageColor3 = t2[v4]

                if not PlayerMarkerSystem._doesMarkerExist(player) then
                    PlayerMarkerSystem._constructMarker(player)
                end

                PlayerMarkerSystem._setColor(player, imageColor3)
            elseif PlayerMarkerSystem._doesMarkerExist(player) then
                PlayerMarkerSystem._destructMarker(player)
            end
        end

        update()
        maid._listenTeamChange = teamValue.Changed:Connect(update)
        maid._listenMyTeamChange = GameUtil.OnTeamChanged:Connect(update)
        maid._listenMyFriendsChange = FriendsService.friendsUpdated:Connect(update)
        maid:GiveTask(player:GetAttributeChangedSignal("CCTVSpotted"):Connect(update))
    end))
    maid:GiveTask(function()
        if PlayerMarkerSystem._doesMarkerExist(player) then
            PlayerMarkerSystem._destructMarker(player)
        end
    end)
end

function PlayerMarkerSystem._doesMarkerExist(player)
    return PlayerMarkerSystem._mapPlayerIdPlayerMarker[player.UserId] ~= nil
end

function PlayerMarkerSystem._constructMarker(player)
    assert(player ~= nil)
    assert(player ~= Players.LocalPlayer)

    if PlayerMarkerSystem._mapPlayerIdPlayerMarker[player.UserId] then
        error(("Player marker already exists for: %s"):format(player.Name))

        return
    end

    local worldMarker = WorldMarker.new()

    worldMarker:SetScreenGui(WorldMarkerSystem.gui)
    worldMarker:SetSizes(t1)
    worldMarker:SetIcon(7028057307)
    PlayerMarkerSystem._playerMarkerGroup:Add(worldMarker)

    local t3 = {}

    t3._worldMarker = worldMarker
    t3._player = player
    PlayerMarkerSystem._mapPlayerIdPlayerMarker[player.UserId] = t3
end

function PlayerMarkerSystem._setColor(player, imageColor3)
    PlayerMarkerSystem._mapPlayerIdPlayerMarker[player.UserId]._worldMarker.FrameInner.ImageColor3 = imageColor3
end

function PlayerMarkerSystem._destructMarker(player)
    assert(player ~= nil)

    local v5 = PlayerMarkerSystem._mapPlayerIdPlayerMarker[player.UserId]

    if not v5 then
        error(("Player marker does not exist for: %s"):format(player.Name))

        return
    end

    PlayerMarkerSystem._mapPlayerIdPlayerMarker[player.UserId] = nil
    PlayerMarkerSystem._playerMarkerGroup:Remove(v5._worldMarker)
    v5._worldMarker:Destroy()
    v5._worldMarker = nil
    v5._player = nil
end

return PlayerMarkerSystem
