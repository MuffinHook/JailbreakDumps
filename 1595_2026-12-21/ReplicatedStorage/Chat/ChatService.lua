local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local TextChatService = game:GetService("TextChatService")
local AdminPermUtils = require(ReplicatedStorage.App.AdminPermUtils)
local GamepassSystem = require(ReplicatedStorage.Gamepass.GamepassSystem)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local RichTextUtils = require(ReplicatedStorage.Std.RichTextUtils)
local Signal = require(ReplicatedStorage.Std.Signal)
local ChatService = {}
local color = Color3.fromRGB(110, 197, 59)
local color2 = Color3.fromRGB(255, 192, 203)
local color3 = Color3.fromRGB(255, 191, 5)
local color4 = Color3.fromRGB(235, 88, 88)
local color5 = Color3.fromHex("f1da10")

ChatService.onMessageIncoming = Signal.new()

function ChatService.init()
    local ChatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")

    if ChatWindowConfiguration then
        ChatWindowConfiguration.TextStrokeTransparency = 0.7
        ChatWindowConfiguration.HeightScale = 0.8
        ChatWindowConfiguration.WidthScale = 0.8
    else
        warn("ChatWindowConfiguration not found")
    end

    local maid = Maid.new()
    local t1 = {}

    local function playerRemoving(player)
        maid[player] = nil
        t1[player] = nil
    end

    local function setPlayerChatData(player)
        local t2 = {
            Tags = {}
        }

        if RunUtils.isMainWorld() and GamepassSystem.doesPlayerOwnCached(player, GamepassUtils.EnumGamepass.VIP) then
            t2.ChatColor = color3
            table.insert(t2.Tags, {
                TagText = "[VIP] ",
                TagColor = color3
            })
        end

        if RunUtils.isTradeWorld() and GamepassSystem.doesPlayerOwnCached(player, GamepassUtils.EnumGamepass.TradingVIP) then
            t2.ChatColor = color2
            table.insert(t2.Tags, {
                TagText = "[TradingVIP] ",
                TagColor = color2
            })
        end

        if player:GetAttribute("IsPartner") then
            table.insert(t2.Tags, {
                TagText = "[Star] ",
                TagColor = color
            })
        end

        if AdminPermUtils.isBadimo(player) then
            t2.ChatColor = color4

            local Tags = t2.Tags

            table.clear(Tags)
            table.insert(t2.Tags, {
                TagText = "[Badimo] ",
                TagColor = color4
            })
        end

        t1[player] = t2
    end

    local function playerAdded(player)
        local playerMaid = Maid.new()

        maid[player] = playerMaid
        setPlayerChatData(player)
        playerMaid:GiveTask(GamepassSystem.OnAnyPlayerAnyOwned:Connect(function(p1, _)
            if p1 == player then
                setPlayerChatData(player)
            end
        end))
        playerMaid:GiveTask(player:GetAttributeChangedSignal("IsPartner"):Connect(function()
            setPlayerChatData(player)
        end))
    end

    for _, player in Players:GetPlayers() do
        playerAdded(player)
    end

    Players.PlayerAdded:Connect(playerAdded)
    Players.PlayerRemoving:Connect(playerRemoving)
    TextChatService.OnIncomingMessage = function(p3)
        local TextChatMessageProperties = Instance.new("TextChatMessageProperties")
        local TextChannel = p3.TextChannel
        local RBXTeam = if TextChannel then string.find(TextChannel.Name, "RBXTeam") else nil

        if p3.TextSource == nil and p3.Metadata == "BadimoSystemMessage" then
            local v1 = color5

            if RichTextUtils.doesTextHaveColor(p3.Text) then
                v1 = RichTextUtils.extractColorFromText(p3.Text)
            else
                TextChatMessageProperties.Text = RichTextUtils.addColorToText(p3.Text, color5)
            end

            TextChatMessageProperties.PrefixText = RichTextUtils.addColorToText("[System]", v1) .. p3.PrefixText
        elseif RBXTeam then
            local v2 = string.sub(TextChannel.Name, RBXTeam + 7)

            TextChatMessageProperties.Text = RichTextUtils.addColorToText(p3.Text, BrickColor.new(v2).Color)
        elseif p3.TextSource then
            local UserId = p3.TextSource.UserId
            local Player = Players:GetPlayerByUserId(UserId)

            if not Player then
                return
            end

            if Player:GetAttribute("ChatLoaded") ~= true and Player ~= Players.LocalPlayer then
                p3.Status = Enum.TextChatMessageStatus.InvalidTextChannelPermissions

                return nil
            end

            local v3 = t1[Player]

            if not v3 then
                return
            end

            local Tags = v3.Tags
            local PrefixText = p3.PrefixText

            for _, tag in Tags do
                local TagColor = tag.TagColor or Color3.new(1, 1, 1)
                local TagText = tag.TagText or ""

                if #TagText > 0 then
                    PrefixText = RichTextUtils.addColorToText(TagText, TagColor) .. PrefixText
                end
            end

            TextChatMessageProperties.PrefixText = PrefixText

            local Text = p3.Text
            local ChatColor = v3.ChatColor or Color3.new(1, 1, 1)

            TextChatMessageProperties.Text = if UserId == 1 then RichTextUtils.addColorToText(Text, Color3.fromHSV(math.random(), 1, 1)) else RichTextUtils.addColorToText(Text, ChatColor)
        end

        ChatService.onMessageIncoming:Fire(p3, TextChatMessageProperties)

        return TextChatMessageProperties
    end
    TextChatService.OnBubbleAdded = function(p4, _)
        if p4.TextSource then
            local BubbleChatMessageProperties = Instance.new("BubbleChatMessageProperties")

            BubbleChatMessageProperties.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)

            return BubbleChatMessageProperties
        end
    end
end

return ChatService
