local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EzUtils = require(ReplicatedStorage.EzUi.EzUtils)
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local UIUtil = {}

UIUtil.ChatModule = nil

function UIUtil.IsSmallScreen()
    return math.min(CurrentCamera.ViewportSize.X, CurrentCamera.ViewportSize.y) <= 500
end

function UIUtil.GetChatModule()
    if UIUtil.ChatModule then
        return UIUtil.ChatModule
    end

    local ChatScript = LocalPlayer.PlayerScripts:FindFirstChild("ChatScript")

    if ChatScript == nil then
        return nil
    end

    local ChatMain = ChatScript:FindFirstChild("ChatMain")

    if ChatMain == nil then
        return nil
    end

    local chatModule
    local ok, result = pcall(function()
        chatModule = require(ChatMain)
    end)

    if not ok then
        warn(result)

        return nil
    end

    UIUtil.ChatModule = chatModule

    return UIUtil.ChatModule
end

function UIUtil.GetChatVisible()
    local ChatModule = UIUtil.GetChatModule()

    if ChatModule == nil or ChatModule.GetVisibility == nil then
        warn("Could not set chat visibility. API changed?")

        return false
    end

    local chatVisible
    local ok, result = pcall(function()
        chatVisible = ChatModule:GetVisibility()
    end)

    if not ok then
        warn(result)
    end

    return chatVisible
end

function UIUtil.SetChatVisible(chatVisible)
    local ChatModule = UIUtil.GetChatModule()

    if ChatModule == nil or ChatModule.SetVisible == nil then
        warn("Could not set chat visibility. API changed?")

        return false
    end

    local ok, result = pcall(function()
        ChatModule:SetVisible(chatVisible)
    end)

    if not ok then
        warn(result)
    end

    return true
end

function UIUtil.getJumpButtonPosition()
    local v1 = UIUtil.IsSmallScreen()
    local v2 = if v1 then 70 else 120

    return v1 and UDim2.new(1, -(v2 * 1.5 - 10), 1, -v2 - 20) or UDim2.new(1, -(v2 * 1.5 - 10), 1, -v2 * 1.75)
end

function UIUtil.selectIfGamepad(ifGamepad)
    EzUtils.selectIfGamepad(ifGamepad)
end

return UIUtil
