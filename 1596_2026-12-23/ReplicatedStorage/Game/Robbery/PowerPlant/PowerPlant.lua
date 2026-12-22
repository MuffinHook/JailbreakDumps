local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Binder = require(ReplicatedStorage.Std.Binder)
local Time = require(ReplicatedStorage.Module.Time)
local Audio = require(ReplicatedStorage.Std.Audio)
local LocalPlayer = game:GetService("Players").LocalPlayer

local function Round(p1)
    return math.floor(p1 / 50 + 0.5) * 50
end

local function comma(p2)
    local v1, v2, v3 = string.match(p2, "^([^%d]*%d)(%d*)(.-)$")

    return v1 .. v2:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v3
end

return {
    Init = function(p3)
        local em = p3.em
        local v4 = Audio.ObjectLocal(LocalPlayer.PlayerGui, 3280045064, {
            Looped = true,
            DoNotPlay = true
        })
        local v5 = Audio.ObjectLocal(LocalPlayer.PlayerGui, 1836781594, {
            Looped = true,
            DoNotPlay = true
        })

        v5.SoundGroup = game:GetService("SoundService").RobberyMusic

        local PowerPlantRobberyGui = ReplicatedStorage.Resource.Robbery.PowerPlant.PowerPlantRobberyGui
        local v6
        local v7 = false

        local function StartRuntime()
            while v7 do
                local xScale = math.sqrt(1 - math.clamp((Time.GetNowSync() - v6.CollectedAt) / v6.Timeout, 0, 1))
                local v8 = v6.BaseWorth * xScale

                PowerPlantRobberyGui.Price.Value.Size = UDim2.new(xScale, 0, 1, 0)

                local TextLabel = PowerPlantRobberyGui.Price.TextLabel
                local v9 = math.floor(v8 / 50 + 0.5) * 50
                local v10, v11, v12 = string.match(v9, "^([^%d]*%d)(%d*)(.-)$")

                TextLabel.Text = ("Uranium Value: $%s"):format(v10 .. v11:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v12)
                wait(0.1)
            end
        end

        local function Show()
            assert(v7 == false)
            v7 = true
            PowerPlantRobberyGui.Parent = LocalPlayer.PlayerGui
            spawn(StartRuntime)
        end

        local function Hide()
            assert(v7 == true)
            PowerPlantRobberyGui.Parent = nil
            v7 = false
        end

        Binder.new("PowerPlantCore", require(script.Parent.Core)):Start()

        local connection

        function em.drrbpvwo()
            Audio.ObjectLocal(LocalPlayer, 1837831244)
            delay(1, function()
                Audio.ObjectLocal(LocalPlayer, 1843025542)
            end)
            v4.Volume = 0
            v4:Play()
            Audio.FadeTo(v4, 0.3, 2)

            if connection ~= nil then
                connection:Disconnect()
                connection = nil
            end

            v5.Volume = 0
            v5:Play()
            connection = Audio.FadeTo(v5, 0.3, 2)
        end

        function em.s4s6lt05()
            if connection ~= nil then
                connection:Disconnect()
                connection = nil
            end

            Audio.FadeTo(v4, 0, 2, function()
                v4:Stop()
            end)

            if v7 == false then
                connection = Audio.FadeTo(v5, 0, 2, function()
                    v5:Stop()
                end)
            end
        end

        function em.dnpdxdx4(p4)
            Audio.ObjectLocal(LocalPlayer, 3280045717)
            v6 = p4
            assert(v7 == false)
            v7 = true
            PowerPlantRobberyGui.Parent = LocalPlayer.PlayerGui
            spawn(StartRuntime)
        end

        function em.caigk2oc()
            Audio.ObjectLocal(script, 1988476450)
        end

        function em.qdxsbv33()
            Audio.FadeTo(v5, 0, 2, function()
                v5:Stop()
            end)

            if v7 == true then
                assert(v7 == true)
                PowerPlantRobberyGui.Parent = nil
                v7 = false
            end
        end

        Binder.new("Piston", require(script.Parent.Piston)):Start()
    end
}
