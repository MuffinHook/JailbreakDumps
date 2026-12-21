local RunService = game:GetService("RunService")
local LocalPlayer = game:GetService("Players").LocalPlayer
game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DuffelBagBinder = require(ReplicatedStorage.Game.DuffelBag.DuffelBagBinder)
local DuffelBagConsts = require(ReplicatedStorage.Game.DuffelBag.DuffelBagConsts)
local RobberyMoneyUI = require(ReplicatedStorage.Game.RobberyMoneyUI.RobberyMoneyUI)
local Binder = require(ReplicatedStorage.Std.Binder)
local Maid = require(ReplicatedStorage.Std.Maid)
local Time = require(ReplicatedStorage.Module.Time)
local Audio = require(ReplicatedStorage.Std.Audio)
local Maid2 = require(ReplicatedStorage.Std.Maid)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local Event, em

local function PlaySound(parent, assetId)
    local Sound = Instance.new("Sound")

    Sound.SoundId = ("rbxassetid://%d"):format(assetId)
    Sound.Volume = 0.75
    Sound.Parent = parent
    Sound:Play()
    delay(1, function()
        game.Debris:AddItem(Sound, Sound.TimeLength)
    end)
end

local t1 = {}

t1.__index = t1

function t1.new(bornAtSync, p1)
    assert(bornAtSync ~= nil)
    assert(p1 ~= nil)

    local self = {}

    setmetatable(self, t1)

    local instance = p1.Layout:GetChildren()[1]

    assert(instance ~= nil)
    self.ModelLayout = instance
    self.Maid = Maid2.new()
    self.BornAtSync = bornAtSync

    if self.ModelLayout:FindFirstChild("Lasers") then
        self:SetupLasers(instance)
    end

    return self
end

function t1.SetupLasers(self, instance)
    local Lasers = instance:WaitForChild("Lasers")

    assert(Lasers)

    local t2 = {}

    for _, child in ipairs(Lasers:GetChildren()) do
        if child.Name == "Laser" or child.Name == "LaserWall" or child.Name == "LaserTrack" then
            local n1 = 2

            if child.Name == "LaserWall" then
                n1 = 5
            elseif child.Name == "LaserTrack" then
                n1 = 7
            end

            local Part = child:WaitForChild("Part", 3)

            table.insert(t2, {
                Part = Part,
                Origin = Part.CFrame,
                Target = child.End.CFrame,
                Period = n1
            })
        end
    end

    self.Maid:GiveTask(RunService.Heartbeat:Connect(function()
        local v1 = Time.GetNowSync() - self.BornAtSync

        for _, value in ipairs(t2) do
            local alpha = math.cos(v1 * (6.283185307179586 / value.Period)) * -0.5 + 0.5

            value.Part.CFrame = value.Origin:lerp(value.Target, alpha)
        end
    end))
    self.Maid:GiveTask(function()
        for _, value in ipairs(t2) do
            value.Part.CFrame = value.Origin
        end
    end)
end

function t1.Destroy(self)
    self.Maid:Destroy()
    self.Maid = nil
end

return {
    Init = function(p4)
        local Event2 = p4.Event
        local em2 = p4.em

        Event = Event2
        em = em2

        local Sound = Instance.new("Sound")

        Sound.SoundId = "rbxassetid://1848209466"
        Sound.Looped = true
        Sound.Volume = 0
        Sound.SoundGroup = game:GetService("SoundService").RobberyMusic
        Sound.Parent = LocalPlayer.PlayerGui

        local v2, v3, connection

        function em.rnh4zgfg(p5, p6, p7, instance)
            if connection then
                return
            end

            local v4
            local maximumValue = instance:FindFirstChild(DuffelBagConsts.MAXIMUM_VALUE_NAME)
            local multValue = instance:FindFirstChild(DuffelBagConsts.MULT_VALUE_NAME)
            local multEnabledValue = instance:FindFirstChild(DuffelBagConsts.MULT_ENABLED_VALUE_NAME)

            connection = RunService.RenderStepped:Connect(function()
                if not v4 then
                    v4 = DuffelBagBinder:Get(instance)
                end

                if v4 and instance.Parent then
                    local v5 = math.floor(p6 + (workspace:GetServerTimeNow() - p5) * p7)
                    local v6 = multEnabledValue.Value and math.ceil(maximumValue.Value * multValue.Value)
                        or maximumValue.Value
                    local v7 = math.clamp(v5, 0, v6)

                    RobberyMoneyUI.SetMoney(v7, v6, true)
                end
            end)
        end

        function em.lyy2iag1(instance)
            if connection then
                connection:Disconnect()
                connection = nil
            end

            local v8 = instance and instance:FindFirstChild(DuffelBagConsts.MULT_ENABLED_VALUE_NAME)

            if v8 then
                v8.Value = not v8.Value
                v8.Value = not v8.Value
            end
        end

        function em.s4xbf8mn(bornAtSync, p8)
            assert(v3 == nil)
            assert(p8 ~= nil)
            v3 = t1.new(bornAtSync, p8)
            Audio.ObjectLocal(LocalPlayer, 1837831244)
            delay(1, function()
                Audio.ObjectLocal(LocalPlayer, 1843025542)
            end)

            if v2 ~= nil then
                v2:Disconnect()
                v2 = nil
            end

            if Sound.Playing == false then
                Sound:Play()
            end

            v2 = Audio.FadeTo(Sound, 1, 5)
        end

        function em.u01c83tp()
            if v3 ~= nil then
                v3:Destroy()
                v3 = nil
            end

            if v2 ~= nil then
                v2:Disconnect()
                v2 = nil
            end

            v2 = Audio.FadeTo(Sound, 0, 5, function()
                Sound:Stop()
            end)

            if connection then
                connection:Disconnect()
                connection = nil
            end
        end

        Binder.new("BankDoorEscapeRoute", function(part)
            local maid = Maid.new()
            local t3 = {
                Name = "Place Dynamite",
                Timed = true,
                Duration = 5,
                Dist = 8,
                Part = part,
                Callback = function(_, p10)
                    if p10 then
                        -- decoded: "fvrncadb"
                        Event:FireServer(
                            "f" .. ("sycrvm"):sub(4, 5):reverse() .. "" .. "" .. ("zmcnuch"):sub(3, 4):reverse() .. "" .. "" .. ("ba3vah4ny"):sub(5, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("exprdgan"):sub(5, 5):reverse() .. "" .. "b",
                            part
                        )
                    end

                    return true
                end
            }

            local function update()
                t3.Enabled = part:GetAttribute("Open") == nil
            end

            t3.Enabled = part:GetAttribute("Open") == nil
            maid:GiveTask(CircleAction.Add(t3, part))
            maid:GiveTask(part:GetAttributeChangedSignal("Open"):Connect(update))

            return maid
        end):Start()
        Binder.new("BankTopFloorButton", function(part)
            local maid = Maid.new()
            local t4 = {
                Name = "Open Shutters",
                Timed = false,
                Dist = 8,
                Part = part,
                Callback = function(_, p12)
                    if p12 then
                        Audio.ObjectLocal(part, 9553471217, {
                            Volume = 0.5
                        })
                        part:FindFirstChild("OpenTopFloorRemote"):FireServer()
                    end

                    return true
                end
            }

            local function update()
                t4.Enabled = part:GetAttribute("ButtonDisabled") ~= true
            end

            t4.Enabled = part:GetAttribute("ButtonDisabled") ~= true
            maid:GiveTask(CircleAction.Add(t4, part))
            maid:GiveTask(part:GetAttributeChangedSignal("ButtonDisabled"):Connect(update))

            return maid
        end):Start()
    end
}
