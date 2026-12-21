local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local EzUtils = require(ReplicatedStorage.EzUi.EzUtils)
local Region = require(ReplicatedStorage.Std.Region)
local RegionUtils = require(ReplicatedStorage.Std.Region.RegionUtils)
local Signal = require(ReplicatedStorage.Std.Signal)
local Interval = require(ReplicatedStorage.Std.Interval)
local Maid = require(ReplicatedStorage.Std.Maid)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local LevelUISystem
local AwardData = require(script.Parent.AwardData)
local SeasonConsts = require(script.Parent.SeasonConsts)
local SeasonUtils = require(script.Parent.SeasonUtils)

local function SelectIfGamepad(ifGamepad)
    EzUtils.selectIfGamepad(ifGamepad)
end

local SeasonSystem = {}

SeasonSystem._maid = Maid.new()
SeasonSystem._mapLevelsAwarded = {}
SeasonSystem.onLevelsAwardedChanged = Signal.new()

function SeasonSystem.init()
    LevelUISystem = require(ReplicatedStorage.Game.Level2.LevelUISystem)

    local SeasonUISystem = require(script.Parent.SeasonUISystem)

    local function playerAdded(player)
        player:WaitForChild(SeasonConsts.HAS_SEASON_PASS_VALUE_NAME).Changed:Connect(function(p1)
            if p1 and SeasonSystem._onSeasonPassOwned then
                SeasonSystem._onSeasonPassOwned:Fire(player)
            end
        end)
    end

    for _, player in ipairs(Players:GetPlayers()) do
        player:WaitForChild(SeasonConsts.HAS_SEASON_PASS_VALUE_NAME).Changed:Connect(function(p1)
            if p1 and SeasonSystem._onSeasonPassOwned then
                SeasonSystem._onSeasonPassOwned:Fire(player)
            end
        end)
    end

    Players.PlayerAdded:Connect(playerAdded)
    waitForChild(ReplicatedStorage, SeasonConsts.OPENED_SEASON_REMOTE_NAME, 30):andThen(function(remote)
        SeasonUISystem._window:GetOnOpenedSignal():Connect(function()
            remote:FireServer()
        end)
    end):catch(warn)
    waitForChild(ReplicatedStorage, SeasonConsts.REDEEM_REMOTE_NAME, 30):andThen(function(redeemRemote)
        SeasonSystem._redeemRemote = redeemRemote
        redeemRemote.OnClientEvent:Connect(function(unrewardedLevels, unrewardedBonus)
            SeasonSystem._unrewardedLevels = unrewardedLevels
            SeasonSystem._unrewardedBonus = unrewardedBonus
            SeasonSystem.displayReward()
        end)
    end):catch(warn)
    waitForChild(LocalPlayer, SeasonConsts.LEVELS_AWARDED_VALUE_NAME, 30):andThen(function(p2)
        local function handle()
            SeasonSystem._mapLevelsAwarded = SeasonUtils.deserializeLevelsAwarded(p2.Value)
            SeasonSystem.onLevelsAwardedChanged:Fire()
        end

        p2.Changed:Connect(handle)
        SeasonSystem._mapLevelsAwarded = SeasonUtils.deserializeLevelsAwarded(p2.Value)
        SeasonSystem.onLevelsAwardedChanged:Fire()
    end):catch(warn)

    if RunUtils.isMainWorld() and not RunUtils.isStudio() and SeasonConsts.SEASONS_ENABLED then
        waitForChild(workspace, "SeasonPrompts", 30):andThen(function(parent)
            task.wait(1)

            local region = Region.new(RegionUtils.ConditionPlayer)

            for _, child in ipairs(parent:GetChildren()) do
                region:AddPart(child)
            end

            region.OnObjAdded:Connect(function()
                if not SeasonUISystem._window:IsOpen() then
                    SeasonUISystem.open()
                end
            end)
            region.OnObjRemoved:Connect(function()
                if SeasonUISystem._window:IsOpen() then
                    SeasonUISystem.close()
                end
            end)
            Interval.every(0.2):Connect(function()
                region:Update({ Players.LocalPlayer })
            end)
        end):catch(warn)
    end
end

function SeasonSystem.getLevelsAwarded()
    return SeasonSystem._mapLevelsAwarded
end

function SeasonSystem.getLevelAwarded(p3)
    return SeasonSystem._mapLevelsAwarded[tostring(p3)]
end

function SeasonSystem.displayReward()
    local RedeemFrame = LevelUISystem.gui.Folder.RedeemFrame
    local Redeem = RedeemFrame.Redeem
    local v1 = false
    local numUnrewardedBonus = #SeasonSystem._unrewardedBonus
    local v2

    if numUnrewardedBonus > 0 then
        v1 = true
        v2 = table.remove(SeasonSystem._unrewardedBonus, 1)
    else
        v2 = table.remove(SeasonSystem._unrewardedLevels, 1)
    end

    if v2 then
        RedeemFrame.Visible = true

        local v3 = v1 and SeasonSystem.getClientBonusAward(v2) or SeasonSystem.getClientLevelAward(v2)

        if not v3.imageId then
            error(("Missing `imageId` for client level award: %d"):format(v2))
        end

        Redeem.Container.Icon.Image = ("rbxassetid://%d"):format(v3.imageId)

        local function redeem()
            SeasonSystem._maid.clickRedeem = nil
            RedeemFrame.Visible = false
            SeasonSystem._redeemRemote:FireServer(v2, v1)
            SeasonSystem.displayReward()
        end

        SeasonSystem._maid.clickRedeem = Redeem.MouseButton1Down:Connect(redeem)
        EzUtils.selectIfGamepad(Redeem)
    end
end

function SeasonSystem.getSeasonPassOwnedSignal()
    if not SeasonSystem._onSeasonPassOwned then
        SeasonSystem._onSeasonPassOwned = Signal.new()
    end

    return SeasonSystem._onSeasonPassOwned
end

function SeasonSystem.doesPlayerOwnSeasonPass(instance)
    assert(instance ~= nil)

    local hasSeasonPassValue = instance:FindFirstChild(SeasonConsts.HAS_SEASON_PASS_VALUE_NAME)

    if hasSeasonPassValue then
        return hasSeasonPassValue.Value
    end

    return false
end

function SeasonSystem.getClientLevelAward(p4)
    assert(p4 ~= nil)
    assert(type(p4) == "number")

    local levelAward = AwardData.Level[p4]

    assert(levelAward, "missing level award")

    return levelAward
end

function SeasonSystem.getClientBonusAward(p5)
    assert(p5 ~= nil)
    assert(type(p5) == "number")

    local bonusAward = AwardData.Bonus[p5]

    assert(bonusAward, "missing bonus award")

    return bonusAward
end

return SeasonSystem
