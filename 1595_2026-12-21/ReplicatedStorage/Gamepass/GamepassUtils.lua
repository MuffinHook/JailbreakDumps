local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enumer = require(ReplicatedStorage.Std.Enumer)
local GamepassData = require(ReplicatedStorage.Gamepass.GamepassData)
local Settings = require(ReplicatedStorage.Resource.Settings)
local listGamepassTitle = {}

for _, value in ipairs(GamepassData) do
    table.insert(listGamepassTitle, value.Title)
end

local GamepassUtils = {}

GamepassUtils.ListGamepassTitle = listGamepassTitle
GamepassUtils.EnumGamepass = Enumer(listGamepassTitle)
GamepassUtils.GIFT_REMOTE_NAME = "GiftGamepassRemote"
GamepassUtils.GAME_PASS_GIFT_DATASTORE_KEY = "GamePassGiftData"
GamepassUtils.PLAYER_ALLOWED_TO_ATTEMPT_GAME_PASS_GIFT_ATTR_NAME = "AllowedToAttemptGamePassGift"
GamepassUtils.PLAYER_GAME_PASS_GIFT_ATTEMPT_RECEIVER_USER_ID_ATTR_NAME = "GamePassGiftReceiverUserId"

function GamepassUtils.Init(p1)
    GamepassUtils.PromptPurchase = assert(p1.PromptPurchase)
end

function GamepassUtils.GetGamepassFromEnum(enum)
    for _, value in ipairs(GamepassData) do
        local Title = value.Title

        if GamepassUtils.EnumGamepass[Title] == enum then
            return value
        end
    end
end

function GamepassUtils.PromptGamepass(enum)
    local Gamepass = GamepassUtils.GetGamepassFromEnum(enum)

    assert(Gamepass)
    GamepassUtils.PromptPurchase(Gamepass)
end

function GamepassUtils.GetGamepassFromPassId(passId)
    for _, value in ipairs(GamepassData) do
        if value.PassId == passId then
            return value
        end
    end
end

function GamepassUtils.GetGiftProductInfoFromGamepass(name)
    for _, value in ipairs(Settings.DevProduct) do
        if value.Type == "GiftGamepass" and value.Name == name then
            return value
        end
    end
end

return GamepassUtils
