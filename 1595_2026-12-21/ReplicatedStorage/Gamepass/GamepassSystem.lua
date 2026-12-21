local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local GamepassUtils = require(script.Parent.GamepassUtils)
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Promise = require(ReplicatedStorage.Std.Promise)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local Signal = require(ReplicatedStorage.Std.Signal)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local t1 = {}
local seen = {}
local GamepassSystem = {}

GamepassSystem.OnAnyOwned = Signal.new()
GamepassSystem.OnAnyPlayerAnyOwned = Signal.new()

function GamepassSystem.Init()
    GamepassSystem.OnAnyOwned:Connect(function(p1)
        seen[p1] = true
    end)
    waitForChild(LocalPlayer, "Gamepasses"):andThen(GamepassSystem.Listen)

    local t3 = {}

    local function playerRemoving(player)
        t3[player] = nil
    end

    local function monitorGamepasses(player)
        local maid = t3[player]
        local Gamepasses = player:WaitForChild("Gamepasses")

        maid:GiveTask(RxInstanceUtils.observeChildren(Gamepasses, function(p2, _)
            GamepassSystem.OnAnyPlayerAnyOwned:Fire(player, p2.Value)
        end))
    end

    local function playerAdded(player)
        t3[player] = Maid.new()

        local maid = t3[player]
        local Gamepasses = player:WaitForChild("Gamepasses")

        maid:GiveTask(RxInstanceUtils.observeChildren(Gamepasses, function(p2, _)
            GamepassSystem.OnAnyPlayerAnyOwned:Fire(player, p2.Value)
        end))
    end

    for _, player in Players:GetPlayers() do
        t3[player] = Maid.new()

        local maid = t3[player]
        local Gamepasses = player:WaitForChild("Gamepasses")

        maid:GiveTask(RxInstanceUtils.observeChildren(Gamepasses, function(p2, _)
            GamepassSystem.OnAnyPlayerAnyOwned:Fire(player, p2.Value)
        end))
    end

    Players.PlayerAdded:Connect(playerAdded)
    Players.PlayerRemoving:Connect(playerRemoving)
end

function GamepassSystem.SetOwned(value)
    assert((GamepassUtils.GetGamepassFromEnum(value)))
    GamepassSystem.OnAnyOwned:Fire(value)

    if t1[value] then
        t1[value]:Fire(value)
    end
end

function GamepassSystem.DoesPlayerOwn(p4)
    assert(p4)
    assert(type(p4) == "number")

    return seen[p4] == true
end

function GamepassSystem.doesPlayerOwnCached(player, gamepassEnum)
    assert(player ~= nil, "missing player")
    assert(player.DisplayName ~= nil, "player was not a player")
    assert(gamepassEnum ~= nil, "missing gamepassEnum")

    local Gamepasses = player:FindFirstChild("Gamepasses")

    if not Gamepasses then
        return false
    end

    for _, child in ipairs(Gamepasses:GetChildren()) do
        if child.Value == gamepassEnum then
            return true
        end
    end

    return false
end

function GamepassSystem.Listen(parent)
    assert(parent)

    local function OnObjAdded(child)
        if child:IsA("IntValue") then
            assert(child.Value > 0)
            GamepassSystem.SetOwned(child.Value)
        end
    end

    for _, child in ipairs(parent:GetChildren()) do
        if child:IsA("IntValue") then
            assert(child.Value > 0)
            GamepassSystem.SetOwned(child.Value)
        end
    end

    parent.ChildAdded:Connect(OnObjAdded)
end

function GamepassSystem.GetGamepassOwnedSignal(p5)
    local signal = t1[p5]

    if signal == nil then
        signal = Signal.new()
        t1[p5] = signal
    end

    return signal
end

local t2 = {}

function GamepassSystem.promiseProperty(p6, p7)
    if t2[p6] then
        return Promise.resolve(t2[p6][p7])
    end

    return Promise.defer(function(resolve)
        local ProductInfo = MarketplaceService:GetProductInfo(p6, Enum.InfoType.GamePass)

        t2[p6] = ProductInfo
        resolve(ProductInfo[p7])
    end)
end

function GamepassSystem.promisePrice(p8)
    return GamepassSystem.promiseProperty(p8, "PriceInRobux")
end

function GamepassSystem.promiseImageId(p9)
    return GamepassSystem.promiseProperty(p9, "IconImageAssetId")
end

return GamepassSystem
