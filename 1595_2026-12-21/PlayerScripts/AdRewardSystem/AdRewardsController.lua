local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AdService = game:GetService("AdService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")

repeat
    task.wait()
until Players.LocalPlayer

repeat
    task.wait()
until Players.LocalPlayer.Character

local Notification = require(ReplicatedStorage.Game.Notification)
local Telemetry = require(script.Parent.Telemetry)
local AdRewardSystem = ReplicatedStorage:WaitForChild("AdRewardSystem")
local AdRewardEvents = AdRewardSystem:WaitForChild("AdRewardEvents")
local ABCheck = AdRewardEvents:WaitForChild("ABCheck")
local ShowAd = AdRewardEvents:WaitForChild("ShowAd")
local PromptCashBooster = AdRewardEvents:WaitForChild("PromptCashBooster")
local AdRewardCashToast = AdRewardSystem:WaitForChild("AdRewardCashToast")

for _, objectValue in AdRewardCashToast:QueryDescendants("ObjectValue#MoveOnSignal") do
    objectValue.Value = PromptCashBooster
end

local CashTimer = AdRewardCashToast:WaitForChild("CashTimer")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local clone, v7
local initialized = false
local v1 = false
local v2 = false
local v3 = false
local n1 = 0
local n2 = 0
local v4 = false
local started = false
local Name
local t1 = {}
local v5

local function getCurrentRegionTag()
    if v5 and v5.GetCurrentRegionTag then
        return v5:GetCurrentRegionTag()
    end

    return nil
end

local t2 = {
    Enum.AdAvailabilityResult.PlayerIneligible,
    Enum.AdAvailabilityResult.DeviceIneligible,
    Enum.AdAvailabilityResult.PublisherIneligible,
    Enum.AdAvailabilityResult.ExperienceIneligible
}

local function isIneligible(p1)
    for _, value in ipairs(t2) do
        if p1 == value then
            return true
        end
    end

    return false
end

local function getCurrentRegionKey()
    local Team = LocalPlayer.Team

    return if Team then Team.Name else nil
end

local function checkForAds()
    if v1 then
        return true
    end

    local ok, result = pcall(function()
        return AdService:GetAdAvailabilityNowAsync(Enum.AdFormat.RewardedVideo)
    end)

    if not (ok and result) then
        return false
    end

    local AdAvailabilityResult = result.AdAvailabilityResult

    if AdAvailabilityResult == Enum.AdAvailabilityResult.IsAvailable then
        v1 = true
        v2 = true

        return true
    end

    if AdAvailabilityResult == Enum.AdAvailabilityResult.NoFill then
        n2 += 1

        if n2 >= 2 then
            v4 = true
        end
    else
        local v8

        for _, value in ipairs(t2) do
            if AdAvailabilityResult == value then
                v8 = true
                v2 = not v8

                return false
            end
        end

        v2 = not false
    end

    return false
end

local function startGlobalSleep()
    n1 = os.time() + 600
    v1 = false
end

local AdRewardsController = {}

function AdRewardsController.TriggerPromptInteracted()
    n1 = os.time() + 600
    v1 = false
end

local function PlayRewardedAd(num)
    if v3 then
        return false
    end

    if num then
        num = tonumber(num)
    end

    v3 = true
    v1 = false
    ShowAd:FireServer(num or 1095222383857795, "generic_watch_to_claim")

    return true
end

local function tweenGuiPosition(value, position: UDim2, moveTime: number)
    local tween = TweenService:Create(
        value,
        TweenInfo.new(moveTime, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
        {
            Position = position
        }
    )

    tween:Play()

    return tween
end

local function setupClickToMoveFrame(adRewardsUI)
    if adRewardsUI:GetAttribute("__AdRewardsBound") then
        return
    end

    adRewardsUI:SetAttribute("__AdRewardsBound", true)

    local Parent = adRewardsUI.Parent
    local Value = adRewardsUI.Value

    if not Parent or not Value then
        warn("[AdRewardsController] ClickToMoveFrame missing button or target frame:", adRewardsUI:GetFullName())

        return
    end

    if not Parent:IsA("GuiButton") then
        warn("[AdRewardsController] ClickToMoveFrame parent is not a GuiButton:", Parent:GetFullName())

        return
    end

    if not Value:IsA("GuiObject") then
        warn("[AdRewardsController] ClickToMoveFrame value is not a GuiObject:", Value:GetFullName())

        return
    end

    local Pos = adRewardsUI:GetAttribute("Pos")
    local MoveTime = adRewardsUI:GetAttribute("MoveTime")

    if typeof(Pos) ~= "UDim2" or typeof(MoveTime) ~= "number" or MoveTime <= 0 then
        warn("[AdRewardsController] ClickToMoveFrame has invalid Pos/MoveTime on", adRewardsUI:GetFullName())
    else
        local Name = Value.Name

        Parent.MouseButton1Down:Connect(function()
            tweenGuiPosition(Value, Pos, MoveTime)
            Telemetry.send("DeclineAd_" .. Name)

            local CurrentRegionTag = if v5 and v5.GetCurrentRegionTag then v5:GetCurrentRegionTag() else nil

            if CurrentRegionTag then
                Telemetry.send("DeclineAdRegion_" .. CurrentRegionTag)
            end

            AdRewardsController.TriggerPromptInteracted()
        end)
    end
end

local function handleAdRewardsUITaggedInstance(adRewardsUI)
    if adRewardsUI:IsA("ObjectValue") and adRewardsUI.Name == "ClickToMoveFrame" then
        setupClickToMoveFrame(adRewardsUI)
    end
end

local function initAdRewardsUI()
    for _, adRewardsUI in ipairs(CollectionService:GetTagged("AdRewardsUI")) do
        if adRewardsUI:IsA("ObjectValue") and adRewardsUI.Name == "ClickToMoveFrame" then
            setupClickToMoveFrame(adRewardsUI)
        end
    end

    CollectionService:GetInstanceAddedSignal("AdRewardsUI"):Connect(handleAdRewardsUITaggedInstance)
end

local function InitRewardAdListener()
    ShowAd.OnClientEvent:Connect(function(p2, p3, p4)
        if p4 ~= "generic_watch_to_claim" then
            return
        end

        v3 = false
        v1 = false

        if v7 and v7.OnAdCompleted then
            v7.OnAdCompleted(p2, p3)
        end
    end)
end

local clone2, connection
local v6 = false

local function formatTime(p5: number)
    p5 = math.floor(p5)

    local v9 = math.floor(p5 / 60)
    local v10 = p5 % 60

    return string.format("%d:%02d", v9, v10)
end

local function initCashTimer()
    if v6 then
        return
    end

    v6 = true

    local AppUI = PlayerGui:WaitForChild("AppUI")

    local function getContainer()
        if not AppUI or not AppUI.Parent then
            return nil
        end

        local Buttons = AppUI:FindFirstChild("Buttons")

        if Buttons and Buttons:IsA("GuiObject") then
            return Buttons
        end

        local TopRight = AppUI:FindFirstChild("TopRight")

        if TopRight and TopRight:IsA("GuiObject") then
            return TopRight
        end

        return nil
    end

    local function applyAppearanceForContainer(container)
        if not clone2 or not container then
            return
        end

        local UIAspectRatioConstraint = clone2:FindFirstChildOfClass("UIAspectRatioConstraint")

        if not UIAspectRatioConstraint then
            UIAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
            UIAspectRatioConstraint.Parent = clone2
        end

        if container.Name == "Buttons" then
            UIAspectRatioConstraint.AspectRatio = 6
        else
            UIAspectRatioConstraint.AspectRatio = 5
        end

        local Minimap = container:FindFirstChild("Minimap")

        if Minimap and Minimap:IsA("GuiObject") then
            local Frame = clone2:FindFirstChild("Frame")

            if Frame and Minimap:FindFirstChild("Time") then
                Frame.BackgroundColor3 = Minimap.Time.ImageColor3
            end
        end
    end

    local function bindTimer()
        if connection then
            connection:Disconnect()
            connection = nil
        end

        if not clone2 then
            return
        end

        clone2.Visible = false

        local function updatetimer(p6)
            if not clone2 or not clone2.Parent then
                return
            end

            clone2.Visible = p6 > 0

            local TextLabel = clone2.Frame.Frame.TextLabel
            local v11 = math.floor(p6)
            local v12 = math.floor(v11 / 60)
            local v13 = v11 % 60

            TextLabel.Text = string.format("%d:%02d", v12, v13)

            local container = getContainer()

            if container then
                applyAppearanceForContainer(container)
            end
        end

        connection = LocalPlayer:GetAttributeChangedSignal("CashMultiplierTimer"):Connect(function()
            local CashMultiplierTimer = LocalPlayer:GetAttribute("CashMultiplierTimer")

            if clone2 then
                if not clone2.Parent then
                    return
                end

                clone2.Visible = CashMultiplierTimer > 0

                local TextLabel = clone2.Frame.Frame.TextLabel
                local v14 = math.floor(CashMultiplierTimer)
                local v15 = math.floor(v14 / 60)
                local v16 = v14 % 60

                TextLabel.Text = string.format("%d:%02d", v15, v16)

                local container = getContainer()

                if container then
                    applyAppearanceForContainer(container)
                end
            end
        end)

        local CashMultiplierTimer = LocalPlayer:GetAttribute("CashMultiplierTimer")

        if typeof(CashMultiplierTimer) == "number" then
            if clone2 then
                if not clone2.Parent then
                    return
                end

                clone2.Visible = CashMultiplierTimer > 0

                local TextLabel = clone2.Frame.Frame.TextLabel
                local v17 = math.floor(CashMultiplierTimer)
                local v18 = math.floor(v17 / 60)
                local v19 = v17 % 60

                TextLabel.Text = string.format("%d:%02d", v18, v19)

                local container = getContainer()

                if container then
                    applyAppearanceForContainer(container)
                end
            end
        elseif clone2 then
            if not clone2.Parent then
                return
            end

            clone2.Visible = false

            local TextLabel2 = clone2.Frame.Frame.TextLabel
            local v20 = math.floor(0)
            local v21 = math.floor(v20 / 60)
            local v22 = v20 % 60

            TextLabel2.Text = string.format("%d:%02d", v21, v22)

            local container2 = getContainer()

            if container2 then
                applyAppearanceForContainer(container2)
            end
        end
    end

    local function ensureTimer()
        if not clone or not clone.Parent then
            return
        end

        local container = getContainer()

        if not container then
            return
        end

        if clone2 and clone2.Parent and clone2.Parent ~= container then
            clone2.Parent = container
            applyAppearanceForContainer(container)
        elseif not clone2 or not clone2.Parent then
            local CashTimer2 = container:FindFirstChild("CashTimer")

            if CashTimer2 and CashTimer2 ~= clone2 then
                CashTimer2:Destroy()
            end

            clone2 = CashTimer:Clone()
            clone2.Name = "CashTimer"
            clone2.Parent = container
            applyAppearanceForContainer(container)
            bindTimer()
        end
    end

    task.spawn(function()
        while true do
            ensureTimer()
            task.wait(1)
        end
    end)
end

local function connectCustomTelemetry()
end

local function startRegionLoop()
    while true do
        task.wait(10)

        local v23 = os.time()

        if not (v23 < n1) then
            if v4 then
                break
            end

            if not v5 or not v5:IsInAnyTeamMatchedRegion() then
                if started then
                    local v24 = Name

                    if v24 then
                        t1[v24] = v23 + 120
                    end

                    if PromptCashBooster then
                        PromptCashBooster:Fire(nil)
                    end

                    started = false
                    Name = nil
                end
            else
                local Team = LocalPlayer.Team
                local Name2 = if not Team then nil else Team.Name

                if not Name2 then
                    if PromptCashBooster and started then
                        PromptCashBooster:Fire(nil)
                    end

                    started = false
                    Name = nil
                else
                    local v25 = t1[Name2]

                    if v25 and v23 < v25 then
                        if PromptCashBooster and started then
                            PromptCashBooster:Fire(nil)
                        end

                        started = false
                        Name = nil
                    else
                        if v7 then
                            v7.EvaluateAllPlacementButtons()
                        end

                        if not started then
                            local CashMultiplierTimer = LocalPlayer:GetAttribute("CashMultiplierTimer")

                            if not (CashMultiplierTimer and typeof(CashMultiplierTimer) == "number" and CashMultiplierTimer > 0)
                                and checkForAds() then
                                if v7 then
                                    v7.EvaluateAllPlacementButtons()
                                end

                                if PromptCashBooster then
                                    PromptCashBooster:Fire(Name2)
                                end

                                started = true
                                Name = Name2
                            end
                        end
                    end
                end
            end
        end
    end

    if PromptCashBooster then
        PromptCashBooster:Fire(nil)
    end

    if clone and clone.Parent then
        clone:Destroy()
        clone = nil
    end
end

local function initNotifications()
    local Notification2 = AdRewardEvents:FindFirstChild("Notification")

    if Notification2 then
        Notification2.OnClientEvent:Connect(function(text)
            task.wait(2)
            Notification.new({
                Style = "Gift",
                Text = text
            })
        end)
    end
end

local function boot()
    task.wait(1)

    local clone2 = AdRewardCashToast:Clone()

    clone2.Parent = PlayerGui
    clone = clone2

    local CashTimer = clone:FindFirstChild("CashTimer")

    if CashTimer then
        CashTimer:Destroy()
    end

    local RobloxAdServicesTeamRegions = AdRewardSystem:WaitForChild("RobloxAdServicesTeamRegions")

    v5 = require(script.Parent:WaitForChild("PlayerRegionTracker")).new(LocalPlayer, RobloxAdServicesTeamRegions)
    v5:Start()

    if not v7 then
        warn("[AdRewardsController] WatchAdButtonControllerModule is nil at boot")
    else
        local ok, result = pcall(function()
            v7.Init({
                PlayerGui = PlayerGui,
                PlayAd = PlayRewardedAd,
                GetAdState = function()
                    return v2, v1, v3
                end,
                GetCurrentRegionTag = getCurrentRegionTag
            })
        end)

        if not ok then
            warn("[AdRewardsController] WatchAdButtonController.Init failed:", result)
        end
    end

    initAdRewardsUI()
    initCashTimer()

    local Notification2 = AdRewardEvents:FindFirstChild("Notification")

    if Notification2 then
        Notification2.OnClientEvent:Connect(function(text)
            task.wait(2)
            Notification.new({
                Style = "Gift",
                Text = text
            })
        end)
    end

    task.spawn(startRegionLoop)
    ShowAd.OnClientEvent:Connect(function(p2, p3, p4)
        if p4 ~= "generic_watch_to_claim" then
            return
        end

        v3 = false
        v1 = false

        if v7 and v7.OnAdCompleted then
            v7.OnAdCompleted(p2, p3)
        end
    end)
end

function AdRewardsController.Init(p7)
    v7 = p7 or v7

    local ok, result = pcall(function()
        return ABCheck:InvokeServer()
    end)

    if ok and result == true then
        initialized = true
    else
        initialized = false
    end

    if initialized == true then
        boot()
    end
end

return AdRewardsController
