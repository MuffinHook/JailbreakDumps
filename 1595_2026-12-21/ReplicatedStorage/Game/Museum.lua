local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UI = require(ReplicatedStorage.Module.UI)
local Maid = require(ReplicatedStorage.Std.Maid)
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local LocalPlayer = game:GetService("Players").LocalPlayer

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

return function(p1)
    local Event = p1.Event
    local em = p1.em
    local Sound = Instance.new("Sound")

    Sound.SoundId = "rbxassetid://1841825097"
    Sound.Looped = true
    Sound.SoundGroup = game:GetService("SoundService").RobberyMusic
    Sound.Parent = LocalPlayer.PlayerGui

    local n1 = 0

    local function FadeInSound()
        local v2 = n1 + 1

        n1 = v2
        Sound:Play()

        for i = 0, 1, 0.015 do
            if n1 ~= v2 then
                return
            end

            Sound.Volume = i
            wait()
        end
    end

    local function FadeOutSound()
        local v3 = n1 + 1

        n1 = v3

        for i = 1, 0, -0.015 do
            if n1 ~= v3 then
                return
            end

            Sound.Volume = i
            wait()
        end

        Sound:Stop()
    end

    local v1 = false

    local function EnterRobbery()
        if v1 then
            return error("Already in robbery")
        end

        v1 = true
        PlaySound(LocalPlayer, 1837831244)
        delay(1, function()
            PlaySound(LocalPlayer, 1843025542)
        end)
        spawn(FadeInSound)
    end

    local function ExitRobbery()
        if not v1 then
            return error("Player not in robbery")
        end

        v1 = false
        spawn(FadeOutSound)
    end

    function em.sugme8st()
        EnterRobbery()
    end

    function em.w3nscspm()
        if not v1 then
            error("Player not in robbery")
        else
            v1 = false
            spawn(FadeOutSound)
        end
    end

    local function Ease_InOutQuad(p2)
        return p2 < 0.5 and 2 * p2 * p2 or -1 - 2 * (p2 - 2) * p2
    end

    local t1 = {}
    local maid = Maid.new()
    local connection

    function em.xpvziub5(p3)
        if not connection then
            return false
        end

        connection:Disconnect()
        connection = nil
        maid:DoCleaning()

        for _, value in next, p3 do
            value.Part.Transparency = 1
            value.Part.Color = Color3.fromRGB(153, 153, 153)
        end
    end

    function em.oiari2a9(list)
        if connection then
            em.xpvziub5()
        end

        for _, value in next, list do
            value.Part.Transparency = 0
        end

        local lastTime = tick()

        for _, value2 in ipairs(list) do
            maid:GiveTask(value2.Part.Touched:Connect(function(hit)
                if not hit:IsDescendantOf(LocalPlayer.Character) then
                    return
                end

                local now = tick()

                if now - lastTime < 0.2 then
                    return
                end

                if now - value2.LastDamage >= 0.5 then
                    lastTime = now
                    value2.LastDamage = now
                    Event:FireServer("jyowa0ww")
                end
            end))
        end

        local function getPeriod(p4)
            return 0.5 * p4.Duration * p4._speed
        end

        connection = RunService.Heartbeat:Connect(function()
            for _, value in next, list do
                if not value._speed then
                    value._speed = 0
                    value._offset = 0
                end

                local Part = value.Part

                Part.Color = if t1.SecurityTripped then Color3.fromRGB(253, 106, 97) else Color3.fromRGB(153, 153, 153)

                local speed = if t1.SecurityTripped then 2 else 1
                local ServerTimeNow = workspace:GetServerTimeNow()
                local v4 = 0.5 * value.Duration * value._speed

                if speed ~= value._speed then
                    value._speed = speed

                    local v6 = 0.5 * value.Duration * value._speed

                    value._offset += (v6 - v4) * ServerTimeNow
                    v4 = v6
                end

                local v5 = GeomUtils.waveTriangle(v4 * ServerTimeNow - value._offset) / 2 + 0.5

                Part.CFrame = value.StartCF:lerp(value.EndCF, v5 < 0.5 and 2 * v5 * v5 or -1 - 2 * (v5 - 2) * v5)
            end
        end)
    end

    function em.bqfsgikz(p5)
        t1 = p5
    end

    local CircleAction = UI.CircleAction

    local function Action(p6, p7)
        if p7 then
            PlaySound(LocalPlayer, 1843025542)
            -- decoded: "nna5zx3s"
            Event:FireServer(
                "n" .. ("pfdz5ananj"):sub(4, 7):reverse():reverse():reverse():reverse():reverse() .. "" .. "x3s",
                p6.Part
            )

            return true
        end
    end

    local function PreUpdateFun(p8)
        p8.Enabled = p8.Part.Parent.Arm.Transparency < 0.5
    end

    local function AddedFun(part)
        local t2 = {
            Name = "Place Dynamite",
            Timed = true,
            Duration = 1,
            Dist = 10,
            PreUpdatePeriod = 0.1,
            Part = part,
            ValidRoot = part.Parent,
            Callback = Action,
            PreUpdateFun = PreUpdateFun
        }

        CircleAction.Add(t2, part)
    end

    local function RemovedFun(museum_DynamiteNode)
        CircleAction.Remove(museum_DynamiteNode)
    end

    for _, museum_DynamiteNode in next, CollectionService:GetTagged("Museum_DynamiteNode") do
        local t3 = {
            Name = "Place Dynamite",
            Timed = true,
            Duration = 1,
            Dist = 10,
            PreUpdatePeriod = 0.1,
            Part = museum_DynamiteNode,
            ValidRoot = museum_DynamiteNode.Parent,
            Callback = Action,
            PreUpdateFun = PreUpdateFun
        }

        CircleAction.Add(t3, museum_DynamiteNode)
    end

    CollectionService:GetInstanceAddedSignal("Museum_DynamiteNode"):Connect(AddedFun)
    CollectionService:GetInstanceRemovedSignal("Museum_DynamiteNode"):Connect(RemovedFun)

    local function Action2(p9, p10)
        if p10 then
            PlaySound(LocalPlayer, 1988477690)
            PlaySound(LocalPlayer, 8473658289)
            -- decoded: "iweq8m50"
            Event:FireServer(
                "i" .. "" .. ("efjjwxj1j"):sub(5, 5):reverse() .. "" .. "" .. ("qqew"):sub(2, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("mnh8e1k"):sub(4, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "m50",
                p9.Part
            )

            return true
        end
    end

    local function PreUpdateFun2(p11)
        p11.Enabled = (p11.HidePart or p11.Part).Transparency < 0.999
    end

    local function AddedFun2(part)
        local hidePart, Parent
        local n2 = 2
        local Name = part.Name

        if Name == "DonutNode" then
            Name = "Giant Donut"
            hidePart = part.Parent.Model.Bread
        elseif Name == "SpinnerRim" then
            Name = "Spinner Rim"
        elseif Name == "DinoBone" then
            Name = "Bone"
            n2 = 1
        elseif Name == "MummyNode" then
            Name = "Mummy"
            hidePart = part.Parent.Glass
            Parent = part.Parent
            n2 = 3
        elseif Name == "Picture" then
            Parent = part.Parent
        end

        local Weight = part:GetAttribute("Weight")
        local t4 = {
            Timed = true,
            Dist = 10,
            PreUpdatePeriod = 0.5,
            Part = part,
            Name = "Grab " .. Name,
            Duration = n2,
            Callback = Action2,
            Update = PreUpdateFun2,
            PreUpdateFun = PreUpdateFun2,
            HidePart = hidePart,
            ValidRoot = Parent,
            Hint = string.format("%d kg", Weight or 0)
        }

        CircleAction.Add(t4, part)
    end

    local function RemovedFun2(museum_Item)
        CircleAction.Remove(museum_Item)
    end

    for _, museum_Item in next, CollectionService:GetTagged("Museum_Item") do
        AddedFun2(museum_Item)
    end

    CollectionService:GetInstanceAddedSignal("Museum_Item"):Connect(AddedFun2)
    CollectionService:GetInstanceRemovedSignal("Museum_Item"):Connect(RemovedFun2)

    local function Action3(p12, p13)
        if p13 then
            PlaySound(LocalPlayer, 1837831244)
            -- decoded: "xxqhjule"
            Event:FireServer(
                "x" .. ("clxxchh"):sub(3, 3):reverse():reverse():reverse() .. "" .. "" .. ("ejsohqgiu2"):sub(5, 6):reverse():reverse():reverse() .. "" .. "" .. ("mfljqvpn"):sub(4, 4):reverse():reverse():reverse() .. "" .. "ule",
                p12.Part
            )

            return true
        end
    end

    local function PreUpdateFun3(p14)
        p14.Enabled = p14.Part.Reflectance < 0.15
    end

    local function AddedFun3(part)
        local t5 = {
            Name = "Pull Lever",
            Timed = true,
            Duration = 1,
            Dist = 10,
            PreUpdatePeriod = 0.5,
            Part = part,
            Callback = Action3,
            PreUpdateFun = PreUpdateFun3
        }

        CircleAction.Add(t5, part)
    end

    local function RemovedFun3(museum_Lever)
        CircleAction.Remove(museum_Lever)
    end

    for _, museum_Lever in next, CollectionService:GetTagged("Museum_Lever") do
        local t6 = {
            Name = "Pull Lever",
            Timed = true,
            Duration = 1,
            Dist = 10,
            PreUpdatePeriod = 0.5,
            Part = museum_Lever,
            Callback = Action3,
            PreUpdateFun = PreUpdateFun3
        }

        CircleAction.Add(t6, museum_Lever)
    end

    CollectionService:GetInstanceAddedSignal("Museum_Lever"):Connect(AddedFun3)
    CollectionService:GetInstanceRemovedSignal("Museum_Lever"):Connect(RemovedFun3)
end
