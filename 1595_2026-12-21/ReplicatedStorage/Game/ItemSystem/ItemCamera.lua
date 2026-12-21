local LocalPlayer = game:GetService("Players").LocalPlayer
local PlayerModule = LocalPlayer.PlayerScripts.PlayerModule
local CameraSensitivity = PlayerModule:FindFirstChild("CameraModule"):FindFirstChild("CameraSensitivity")

PlayerModule:FindFirstChild("CameraModule"):FindFirstChild("CameraOffset").Value = Vector3.new(2, 1, 0.25)

local Cameras = require(PlayerModule):GetCameras()
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Game.Paraglide)
local GameSettingsService = require(ReplicatedStorage.GameSettings.GameSettingsService)
local gameSettingType = require(ReplicatedStorage.GameSettings.gameSettingType)
local gameSettingCategory = require(ReplicatedStorage.GameSettings.gameSettingCategory)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
require(ReplicatedStorage.EzUi.Utils)
local Logic = require(ReplicatedStorage.Module.Logic)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local CurrentCamera = workspace.CurrentCamera
local n1 = 0
local n2 = 0
local ItemCamera = {}

ItemCamera.Locked = true

local function GetLocalAccessoryParts()
    local localAccessoryParts = {}

    if LocalPlayer.Character then
        for _, basePart in LocalPlayer.Character:QueryDescendants("BasePart#Handle") do
            if basePart.Parent:IsA("Accessory")
                and (basePart:FindFirstChild("BodyBackAttachment") or basePart:FindFirstChild("NeckAttachment")) then
                table.insert(localAccessoryParts, basePart)
            end
        end
    end

    return localAccessoryParts
end

local function HideAccessories()
    for _, localAccessoryPart in GetLocalAccessoryParts() do
        localAccessoryPart.LocalTransparencyModifier = 0.8
    end
end

local function ShowAccessories()
    local Character = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Head")

    for _, localAccessoryPart in GetLocalAccessoryParts() do
        localAccessoryPart.LocalTransparencyModifier = if Character then Character.LocalTransparencyModifier else 0
    end
end

local Spring, Spring2

local function InputChanged(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        local Delta = input.Delta

        n1 -= Delta.X * 0.005
        n2 -= Delta.Y * 0.005
        n2 = math.clamp(n2, -1.4, 1.2)
    end
end

function ItemCamera.Init()
    Spring = Logic.MakeSpring()
    Spring.Target = 70
    Spring.v = 0
    Spring.p = Spring.Target
    Spring.Damp = 0.9
    Spring.Freq = 20
    Spring2 = Logic.MakeSpring()
    Spring2.Target = 0
    Spring2.v = 0
    Spring2.p = Spring2.Target
    Spring2.Damp = 0.9
    Spring2.Freq = 40
    UserInputService.InputChanged:Connect(InputChanged)

    local uiSetting = {
        name = "weaponCamLock",
        title = "Weapon Camera Lock",
        defaultValue = true,
        order = 200,
        type = gameSettingType.Checkbox,
        category = gameSettingCategory.Combat
    }

    GameSettingsService.add(uiSetting)

    local function handleSetting(locked)
        ItemCamera.setLocked(locked)
    end

    local value = uiSetting:getValue()

    ItemCamera.setLocked(value)
    uiSetting.onChanged:Connect(handleSetting)
    ItemCamera.UISetting = uiSetting
end

local recoilSpring, v2
local v1 = false

ItemCamera.equipped = false

function ItemCamera.Adjust(p1)
    n1 += p1.Y
    n2 += p1.X
end

function ItemCamera.SetRecoilSpring(recoilSpring2)
    assert(recoilSpring2)
    recoilSpring = recoilSpring2
end

function ItemCamera.setLocked(locked)
    ItemCamera.Locked = locked
    ItemCamera.updateMouseLock()
end

function ItemCamera.updateMouseLock()
    local humanoid = PlayerUtils.getHumanoid(LocalPlayer)
    local activeMouseLockController = Cameras.activeMouseLockController

    if activeMouseLockController then
        local LastInputType = UserInputService:GetLastInputType()

        if (ItemCamera.Locked or InputUtils.isTouch() or LastInputType == Enum.UserInputType.Gamepad1)
            and ItemCamera.equipped
            and not humanoid.Sit
            and not humanoid.PlatformStand then
            if not activeMouseLockController:GetIsMouseLocked() then
                activeMouseLockController:OnMouseLockToggled()
            end
        elseif activeMouseLockController:GetIsMouseLocked() then
            activeMouseLockController:OnMouseLockToggled()
        end
    end

    local autoRotate = not ItemCamera.getMouseLocked()

    if humanoid and humanoid.AutoRotate ~= autoRotate then
        humanoid.AutoRotate = autoRotate
    end
end

function ItemCamera.getMouseLocked()
    local activeMouseLockController = Cameras.activeMouseLockController

    return activeMouseLockController and activeMouseLockController:GetIsMouseLocked()
end

function ItemCamera.getSensitivity()
    return CameraSensitivity.Value
end

function ItemCamera.setSensitivity(value)
    local sensitivity = ItemCamera.getSensitivity()

    CameraSensitivity.Value = value

    return function()
        CameraSensitivity.Value = sensitivity
    end
end

local lastTime = os.clock()

function ItemCamera.Update()
    local now = os.clock()
    local dt = now - lastTime

    lastTime = now
    ItemCamera.updateMouseLock()

    if ItemCamera.getMouseLocked() then
        local rootPart = PlayerUtils.getRootPart(LocalPlayer)

        if rootPart then
            local _CFrame = rootPart.CFrame

            rootPart.CFrame = CFrame.lookAt(
                Vector3.new(),
                (CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
            ) + _CFrame.p
        end
    end

    CurrentCamera.FieldOfView = Spring:Update()

    local v3 = if recoilSpring then recoilSpring:Update() else nil

    if v3 then
        CurrentCamera.CFrame = CurrentCamera.CFrame * CFrame.Angles(0, v3.Y * dt * 60, 0) * CFrame.Angles(v3.X * dt * 60, 0, 0)
    end
end

function ItemCamera.Zoom(target)
    Spring:SetTarget(target)
end

function ItemCamera.GetCameraDistance()
    local activeCameraController = Cameras.activeCameraController

    if not activeCameraController then
        return 0
    end

    return activeCameraController:GetCameraToSubjectDistance()
end

function ItemCamera.SetCameraDistance(cameraDistance)
    local activeCameraController = Cameras.activeCameraController

    if not activeCameraController then
        return 0
    end

    return activeCameraController:SetCameraToSubjectDistance(cameraDistance)
end

function ItemCamera.OnItemEquipped(p2, p3)
    ItemCamera.equipped = true

    local Character = LocalPlayer.Character

    assert(Character)
    assert((Character:FindFirstChild("Humanoid")))

    if not (p2 and math.abs(Spring2.Target - 2) <= 0.01) then
        Spring2.p = 0
        Spring2.v = 0
        Spring2.t = tick()
        Spring2:SetTarget(2)
    end

    v1 = true
    v2 = { Character, workspace.Items }

    if not p3 then
        for _, localAccessoryPart in GetLocalAccessoryParts() do
            localAccessoryPart.LocalTransparencyModifier = 0.8
        end
    end

    ItemCamera.Update()
    PlayerModule:FindFirstChild("CameraModule"):FindFirstChild("DisableAutoRotate").Value = true
end

function ItemCamera.OnItemUnequipped()
    ItemCamera.equipped = false
    Spring.p = 70
    Spring.Target = Spring.p
    CurrentCamera.FieldOfView = 70

    local Character = LocalPlayer.Character

    assert(Character)

    local Character2 = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Head")

    for _, localAccessoryPart in GetLocalAccessoryParts() do
        localAccessoryPart.LocalTransparencyModifier = if Character2 then Character2.LocalTransparencyModifier else 0
    end

    ItemCamera.updateMouseLock()
    PlayerModule:FindFirstChild("CameraModule"):FindFirstChild("DisableAutoRotate").Value = false
end

return ItemCamera
