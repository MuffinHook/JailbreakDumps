local CurrentCamera = workspace.CurrentCamera
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")
local UserInputService = game:GetService("UserInputService")
local VoiceChatService = game:GetService("VoiceChatService")
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local isStudio = RunUtils.isStudio()
local Localization = require(ReplicatedStorage.Module.Localization)
local CinematicCamera = require(ReplicatedStorage.Module.CinematicCamera)
require(ReplicatedStorage.Game.GameUtil)
local InventoryItemSystem = require(ReplicatedStorage.Inventory.InventoryItemSystem)
local TeamShared = require(ReplicatedStorage.App.TeamShared)
local WorldTeleportConsts = require(ReplicatedStorage.WorldTeleport.WorldTeleportConsts)
local RunConsts = require(ReplicatedStorage.App.RunConsts)
local ScreenFade = require(ReplicatedStorage.App.ScreenFade)
local EzUtils = require(ReplicatedStorage.EzUi.EzUtils)
local GamepassSystem = require(ReplicatedStorage.Gamepass.GamepassSystem)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local Notification = require(ReplicatedStorage.Game.Notification)
local WorldMarkerSystem = require(ReplicatedStorage.Game.WorldMarker.WorldMarkerSystem)
local Settings = require(ReplicatedStorage.Resource.Settings)
local Roact = require(ReplicatedStorage.Roact)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local TeamSelectConsts = require(ReplicatedStorage.TeamSelect.TeamSelectConsts)
local TeamSelect = require(ReplicatedStorage.TeamSelect.UI.TeamSelect)
local createElement = Roact.createElement
local t1 = {}

t1.City2_Start = {
    p = Vector3.new(-93.27, 62.17, 431.17),
    LookVector = Vector3.new(0.17, -0.26, 0.95)
}
t1.PoliceBase1 = {
    p = Vector3.new(-1173.16, 43.35, -1573.47),
    LookVector = Vector3.new(0.02, -0.02, -1)
}
t1.City2_Stop = {
    p = Vector3.new(39.03, 62.17, 1179.24),
    LookVector = Vector3.new(0.17, -0.26, 0.95)
}
t1.Prisoner_Cells = {
    p = Vector3.new(-1391.62, 4.1, -1963.13),
    LookVector = Vector3.new(-0.78, -0.3, -0.55)
}
t1.Prisoner_Yard = {
    p = Vector3.new(-1145.53, 18.85, -1858.03),
    LookVector = Vector3.new(-0.71, 0, 0.71)
}
t1.Prisoner_Foodcourt = {
    p = Vector3.new(-1424.46, 45.49, -1763.45),
    LookVector = Vector3.new(-0.01, -0.49, -0.87)
}
t1.City1_Start = {
    p = Vector3.new(-1088.8, 117.12, -2020.93),
    LookVector = Vector3.new(-0.5, -0.02, 0.86)
}
t1.City1_Stop = {
    p = Vector3.new(-1301.44, 68.33, -1581.19),
    LookVector = Vector3.new(-0.46, -0.02, 0.89)
}
t1.City3_Start = {
    p = Vector3.new(655.74, 71.57, -1052.78),
    LookVector = Vector3.new(-0.57, 0.03, -0.82)
}
t1.City3_Stop = {
    p = Vector3.new(230.68, 57.86, -1542.1),
    LookVector = Vector3.new(-0.55, 0.03, -0.83)
}
t1.PoliceBase2 = {
    p = Vector3.new(739.13, 38.91, 1125.97),
    LookVector = Vector3.new(-0.81, 0.09, -0.57)
}

local t2 = {}

for key, _ in t1 do
    t2[key] = {
        p = Vector3.new(0, 0, 0),
        LookVector = Vector3.new(0, 0, -1)
    }
end

local function SelectIfGamepad(ifGamepad)
    EzUtils.selectIfGamepad(ifGamepad)
end

local function Ease_InOutQuad(p1)
    return p1 < 0.5 and 2 * p1 * p1 or -1 - 2 * (p1 - 2) * p1
end

local Event, em, OnJump
local TeamChooseUI = {}

TeamChooseUI.ColorCorrection = nil
TeamChooseUI.Maid = Maid.new()

function TeamChooseUI.Init(p2)
    Event = p2.Event
    em = p2.em
    OnJump = p2.OnJump
    TeamChooseUI.ColorCorrection = Lighting:FindFirstChild("ColorCorrection")

    function em.qsnmx8sr()
        TeamChooseUI.Hide()
    end

    function em.q1t5yrjq(p3)
        if TeamShared.isTeamSwitchingEnabled() then
            TeamChooseUI.Show(p3)
        end
    end

    RxInstanceUtils.waitForChild(ReplicatedStorage, "TeamCameraPositions", 10):andThen(function(parent)
        for _, child in parent:GetChildren() do
            t1[child.Name] = {
                p = child.Position,
                LookVector = child.CFrame.LookVector
            }
        end
    end)

    if not isStudio or Settings.Test.ChooseTeamInitially then
        em.q1t5yrjq(true)
    end
end

function TeamChooseUI.Show(p4)
    local Maid = TeamChooseUI.Maid
    local ColorCorrection = TeamChooseUI.ColorCorrection

    assert(ColorCorrection)

    local v1
    local screenFade = ScreenFade.new()
    local n1 = 0
    local n2 = 0
    local CinematicCamera2 = CinematicCamera.MakeCinematicCamera()

    local function UpdateCamera()
        n2 += 1
        ColorCorrection.TintColor = Color3.new(1, 1, 1)

        local v4 = if RunUtils.isStudio() then t2 else t1

        n1 = n1 % 3 + 1

        local cframe = v4["City" .. n1 .. "_Start"]
        local v5 = v4["City" .. n1 .. "_Stop"]
        local v6 = CFrame.new(Vector3.new(), cframe.LookVector) + cframe.p
        local v7 = CFrame.new(Vector3.new(), v5.LookVector) + v5.p

        CinematicCamera2.StartPosition = v6.p
        CinematicCamera2.TargetPosition = v7.p
        CinematicCamera2.LookVector = v6.LookVector
        CinematicCamera2.TargetLookVector = nil
    end

    local lastTime = tick()
    local v2 = p4 ~= nil

    local function RenderStepped(dt)
        local now = tick()
        local v8 = now - lastTime

        if CurrentCamera.CameraType ~= Enum.CameraType.Scriptable then
            CurrentCamera.CameraType = Enum.CameraType.Scriptable
        end

        if v2 then
            if v8 >= 24 then
                UpdateCamera()
                lastTime = now
            end

            local v9 = v8 / 24

            if v9 <= 0.1 and n2 ~= 1 then
                local v10 = v9 / 0.1
                local v11 = v10 < 0.5 and 2 * v10 * v10 or -1 - 2 * (v10 - 2) * v10

                ColorCorrection.TintColor = Color3.new(v11, v11, v11)
            elseif v9 >= 0.9 then
                local v12 = 1 - (v9 - 0.9) / 0.1
                local v13 = v12 < 0.5 and 2 * v12 * v12 or -1 - 2 * (v12 - 2) * v12

                ColorCorrection.TintColor = Color3.new(v13, v13, v13)
            end

            CinematicCamera.StepCinematicCamera(dt, CinematicCamera2, 0.1, v9)
        end
    end

    Maid:GiveTask(RunService.RenderStepped:Connect(RenderStepped))
    UpdateCamera()

    local v3 = false

    local function play()
        if v3 then
            return
        end

        if TeamShared.isTeamFull(v1) then
            v1 = nil
            Notification.new({
                Text = Localization:FormatByKey("Teams.TeamFull")
            })

            return
        end

        v3 = true
        screenFade:FadeToLinear(0, 0.3)
        -- decoded: "gjgss5l4"
        Event:FireServer(
            "g" .. ("yjv1b"):sub(2, 2):reverse() .. "" .. "" .. ("asgi6"):sub(2, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("ksq8di"):sub(2, 2):reverse():reverse():reverse() .. "" .. "" .. ("n902l5wj2l"):sub(5, 6):reverse():reverse():reverse():reverse():reverse() .. "" .. "4",
            v1
        )
        Maid:GiveTask(task.delay(2, function()
            screenFade:Set(1)
            v3 = false
        end))
    end

    local ref = Roact.createRef()

    local function getComponent()
        local yScale = if EzUtils.isSmallScreen() then 1 else 0.84
        local n3 = 0
        local n4 = 0

        for _, child in Teams:GetChildren() do
            if child.Name == "Police" then
                n3 += #child:GetPlayers()
            else
                n4 += #child:GetPlayers()
            end
        end

        local isDefault = RunUtils.getPlaceType() == "Default"

        if RunUtils.getPlaceType() ~= "VoiceChat" then
        end

        local isPro = RunUtils.getPlaceType() == "Pro"
        local serverButtons = {
            {
                onClicked = function()
                    local v14 = if isDefault then "VoiceChat" else "Default"
                    local ok, result = pcall(function()
                        return (VoiceChatService:IsVoiceEnabledForUserIdAsync(Players.LocalPlayer.UserId))
                    end)

                    if isDefault and not (ok and result) then
                        Notification.new({
                            Text = "Enable voice chat to join voice chat servers!"
                        })
                    else
                        ReplicatedStorage.TeamSelect:FindFirstChild(TeamSelectConsts.TELEPORT_PLACE_TYPE_REMOTE_NAME):FireServer(v14)
                    end
                end,
                text = if isDefault then "VOICECHAT" else "MAIN SERVERS",
                image = if isDefault then 89371775086689 else 17010676017,
                gamepadKey = if isDefault then Enum.KeyCode.ButtonY else Enum.KeyCode.ButtonB
            },
            {
                onClicked = function()
                    local v15 = if isPro then "VoiceChat" else "Pro"
                    local ok, result = pcall(function()
                        return (VoiceChatService:IsVoiceEnabledForUserIdAsync(Players.LocalPlayer.UserId))
                    end)

                    if isPro and not (ok and result) then
                        Notification.new({
                            Text = "Enable voice chat to join voice chat servers!"
                        })
                    elseif not isPro and Players.LocalPlayer.AccountAge < 60 then
                        Notification.new({
                            Text = "Your account needs to be 60 days old to enter High Roller servers."
                        })
                    elseif not isPro and not Players.LocalPlayer:GetAttribute("ProServerAccess") then
                        Notification.new({
                            Text = "You need $5 million to enter High Roller servers!"
                        })
                    else
                        ReplicatedStorage.TeamSelect:FindFirstChild(TeamSelectConsts.TELEPORT_PLACE_TYPE_REMOTE_NAME):FireServer(v15)
                    end
                end,
                text = if isPro then "VOICECHAT" else "HIGH ROLLER",
                image = if isPro then 89371775086689 else 75230250233090,
                gamepadKey = if isPro then Enum.KeyCode.ButtonY else Enum.KeyCode.ButtonB
            },
            {
                text = "TRADING",
                image = 81857602709622,
                onClicked = function()
                    if not GamepassSystem.DoesPlayerOwn(GamepassUtils.EnumGamepass.TradingVIP) then
                        GamepassUtils.PromptGamepass(GamepassUtils.EnumGamepass.TradingVIP)
                    else
                        ReplicatedStorage:FindFirstChild(WorldTeleportConsts.TELEPORT_TO_WORLD_FROM_TEAM_SWITCH_NAME):FireServer(RunConsts.TRADE_WORLD_NAME)
                    end
                end,
                gamepadKey = Enum.KeyCode.ButtonX
            }
        }

        if workspace:GetServerTimeNow() < TeamSelectConsts.OG_JB_END_TIME then
            table.insert(serverButtons, 1, {
                text = "OG JAILBREAK",
                onClicked = function()
                    ReplicatedStorage.TeamSelect:FindFirstChild(TeamSelectConsts.TELEPORT_PLACE_TYPE_REMOTE_NAME):FireServer("Hang")
                end,
                textColor = Color3.fromHex("e88839")
            })
        end

        local AllowCriminalSpawn = Players.LocalPlayer:GetAttribute("AllowCriminalSpawn")
        local allowCriminal = AllowCriminalSpawn ~= nil and AllowCriminalSpawn
        local isGamepad = InputUtils.isGamepad()

        Maid.gamepadInput = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed or not v2 or input.UserInputType ~= Enum.UserInputType.Gamepad1 then
                return
            end

            local KeyCode = input.KeyCode

            if KeyCode == Enum.KeyCode.ButtonL1 then
                v1 = Settings.EnumTeam.Police
                play()
            elseif KeyCode == Enum.KeyCode.ButtonR1 then
                v1 = if allowCriminal then Settings.EnumTeam.Criminal else Settings.EnumTeam.Prisoner
                play()
            else
                for _, serverButton in serverButtons do
                    if serverButton.gamepadKey == KeyCode then
                        serverButton.onClicked()

                        return
                    end
                end
            end
        end)

        return createElement("ScreenGui", {
            IgnoreGuiInset = true,
            Enabled = v2
        }, {
            TeamSelect = createElement(TeamSelect, {
                size = UDim2.fromScale(1, yScale),
                numPolice = n3,
                numCriminals = n4,
                criminalButtonRef = ref,
                allowCriminal = allowCriminal,
                isGamepad = isGamepad,
                onTeamSelected = function(p5)
                    v1 = p5
                    play()
                end,
                serverButtons = serverButtons
            })
        })
    end

    local TeamSelectGui = Roact.mount(getComponent(), Players.LocalPlayer.PlayerGui, "TeamSelectGui")

    if ref:getValue() then
        local value = ref:getValue()

        EzUtils.selectIfGamepad(value)
    end

    Maid:GiveTask(function()
        Roact.unmount(TeamSelectGui)
    end)

    local function update()
        Roact.update(TeamSelectGui, getComponent())
    end

    for _, child in Teams:GetChildren() do
        Maid:GiveTask(child.PlayerAdded:Connect(update))
        Maid:GiveTask(child.PlayerRemoved:Connect(update))
    end

    Maid:GiveTask(InputUtils.onInputTypeChanged:Connect(update))
    Maid:GiveTask(function()
        CurrentCamera.CameraType = Enum.CameraType.Custom

        local humanoid = CharacterUtils.getHumanoid(Players.LocalPlayer.Character)

        if humanoid then
            CurrentCamera.CameraSubject = humanoid
        end

        screenFade:FadeToLinear(1, 0.3)
        task.delay(0.3, function()
            screenFade:Destroy()
        end)
    end)
    InventoryItemSystem.unequipAll()
    OnJump()
    em.iten2ty6(true)
    Maid:GiveTask(function()
        ColorCorrection.TintColor = Color3.new(1, 1, 1)
    end)

    if not p4 then
        screenFade:FadeToLinear(0, 0.3)
        Maid:GiveTask(task.delay(0.4, function()
            v2 = true
            Roact.update(TeamSelectGui, getComponent())
            screenFade:FadeToLinear(1, 0.3)
        end))
    end

    local gui = WorldMarkerSystem.gui

    if gui then
        gui.Enabled = false
        Maid:GiveTask(function()
            gui.Enabled = true
        end)
    end
end

function TeamChooseUI.Hide()
    TeamChooseUI.Maid:DoCleaning()
end

return TeamChooseUI
