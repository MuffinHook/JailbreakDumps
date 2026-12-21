local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TrainSystem = require(ReplicatedStorage.Game.TrainSystem)
local Joint = require(ReplicatedStorage.Std.Joint)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local Event, em, ScreenGui

local function comma(p1)
    local v1, v2, v3 = string.match(p1, "^([^%d]*%d)(%d*)(.-)$")

    return v1 .. v2:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v3
end

local function FormatMoney(p2)
    local v4 = if p2 >= 0 then "" else "-"
    local v5 = math.abs(p2)
    local v6, v7, v8 = string.match(v5, "^([^%d]*%d)(%d*)(.-)$")

    return ("%s$%s"):format(v4, v6 .. v7:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v8)
end

local function PlaySound(parent, assetId)
    local Sound = Instance.new("Sound")

    Sound.SoundId = ("rbxassetid://%d"):format(assetId)
    Sound.Volume = 0.75
    Sound.RollOffMode = Enum.RollOffMode.InverseTapered
    Sound.Parent = parent
    Sound:Play()
    delay(1, function()
        game.Debris:AddItem(Sound, Sound.TimeLength)
    end)
end

local function OpenRoofDoorRaw(p3, p4)
    local part = assert(p3.Model.Model:FindFirstChild("Glass" .. tostring(p4)), "missing glassPart")

    if p3.GlassIndexOpen[p4] then
        return
    end

    p3.GlassIndexOpen[p4] = true
    part.CanCollide = false
    part.Transparency = 1
    PlaySound(part, 848150421)
    CircleAction.Remove(part)

    return true
end

local function OpenSideDoorRaw(p5, p6)
    local v9 = assert(p5.Model.Skeleton:FindFirstChild("Door" .. tostring(p6)), "missing doorModel")

    if p5.DoorIndexOpen[p6] then
        return
    end

    p5.DoorIndexOpen[p6] = true
    p5.DoorOpenFuncs[p6]()
    CircleAction.Remove(v9)

    return true
end

local cframe = CFrame.new()

local function SetupPassengerCar(p7)
    local circleActionSpecs = {}

    local function GrabAction(p8, p9)
        if p9 then
            p8.IsMine = true
            -- decoded: "glynb6is"
            Event:FireServer(
                "g" .. ("bylo"):sub(2, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("dbnjyv"):sub(2, 3):reverse() .. "" .. "" .. ("y66vae9"):sub(3, 3):reverse():reverse():reverse() .. "" .. "is",
                p7.SystemId,
                p7.Id,
                p8.SpawnName,
                p8.ItemName
            )
        end

        return true
    end

    p7.Items = {}

    local Model = p7.Model

    if p7.Name == "PassengerArmor" then
        for _, child in Model.Model.Cash:GetChildren() do
            local circleActionSpec = {
                Name = "Grab Cash",
                Timed = true,
                Duration = 0.65,
                Dist = 6,
                Part = child,
                Callback = GrabAction,
                SpawnName = child.Name,
                ItemName = "RackOfCash"
            }

            CircleAction.Add(circleActionSpec, child)
            table.insert(circleActionSpecs, circleActionSpec)
            p7.Items[child.Name] = child
        end
    else
        local Spawns = Model.Model.Spawns

        for _, child in next, Spawns:GetChildren() do
            local chosenItem = p7.ChosenItems[child.Name]

            if chosenItem then
                local clone = ReplicatedStorage.Resource.TrainGrabItems[chosenItem]:Clone()

                clone.CanCollide = false

                local cframe2 = child.CFrame * CFrame.new(0, clone.Size.Y * 0.5, 0) * CFrame.Angles(0, (math.random() - 0.5) * 2 * 0.1, 0)

                Joint.CustomWeld(clone, p7.Base, cframe2:toObjectSpace(p7.Base.CFrame), cframe)
                clone.Anchored = false
                clone.Parent = Model
                p7.Items[child.Name] = clone

                local circleActionSpec = {
                    Timed = true,
                    Duration = 0.65,
                    Dist = 6,
                    Part = clone,
                    Name = ("Grab %s"):format(chosenItem:lower()),
                    Callback = GrabAction,
                    SpawnName = child.Name,
                    ItemName = chosenItem
                }

                CircleAction.Add(circleActionSpec, clone)
                table.insert(circleActionSpecs, circleActionSpec)
            end

            child:Destroy()
        end
    end

    if p7.Name ~= "PassengerArmor" then
        local function Action(p10, p11)
            if p11 then
                if not OpenRoofDoorRaw(p7, p10.GlassIndex) then
                    return false
                end

                -- decoded: "syp6md8n"
                Event:FireServer(
                    "s" .. ("v51qpyh"):sub(5, 6):reverse():reverse():reverse() .. "" .. "" .. ("is5c8dm6ce"):sub(5, 8):reverse() .. "" .. "n",
                    p7.SystemId,
                    p7.Id,
                    p10.GlassIndex
                )
            end

            return true
        end

        for i = 1, 2 do
            local Glass = Model.Model:FindFirstChild("Glass" .. tostring(i))
            local circleActionSpec = {
                Name = "Break Glass",
                Timed = true,
                NoRay = true,
                Duration = 1.5,
                Dist = 10,
                Part = Glass,
                ValidRoot = p7.Model,
                Callback = Action,
                GlassIndex = i
            }

            CircleAction.Add(circleActionSpec, Glass)
            table.insert(circleActionSpecs, circleActionSpec)
        end
    end

    local function SideDoorAction(p12, p13)
        if p13 then
            local DoorIndex = p12.DoorIndex
            local v10 = assert(p7.Model.Skeleton:FindFirstChild("Door" .. tostring(DoorIndex)), "missing doorModel")
            local v11 = p7.DoorIndexOpen[DoorIndex]
            local v12

            if v11 then
                v12 = nil
            else
                p7.DoorIndexOpen[DoorIndex] = true
                p7.DoorOpenFuncs[DoorIndex]()
                CircleAction.Remove(v10)
                v12 = true
            end

            if not v12 then
                return false
            end

            -- decoded: "h0luz1uk"
            Event:FireServer(
                "h" .. ("ju0ser"):sub(3, 3):reverse() .. "" .. "" .. ("kwlv"):sub(3, 3):reverse() .. "" .. "" .. ("d2zurqy"):sub(3, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("ka11oj3"):sub(4, 4):reverse():reverse():reverse() .. "" .. "uk",
                p7.SystemId,
                p7.Id,
                p12.DoorIndex
            )
        end

        return true
    end

    for i = 1, 2 do
        local Door = Model.Skeleton:FindFirstChild("Door" .. tostring(i))

        if Door then
            local circleActionSpec = {
                Name = "Open Door",
                Timed = false,
                NoRay = true,
                Dist = 10,
                Part = Door.PrimaryPart,
                ValidRoot = p7.Model,
                Callback = SideDoorAction,
                DoorIndex = i
            }

            CircleAction.Add(circleActionSpec, Door)
            table.insert(circleActionSpecs, circleActionSpec)
        end
    end

    p7.CircleActionSpecs = circleActionSpecs
    p7.GlassIndexOpen = {}
    p7.DoorIndexOpen = {}
end

local function OnCarCreated(p14)
    if p14.Name:sub(1, 9) == "Passenger" then
        SetupPassengerCar(p14)
    end
end

local function OnCarDestroyed(p15)
    if p15.Name:sub(1, 9) == "Passenger" then
        if p15.CircleActionSpecs then
            for _, circleActionSpec in next, p15.CircleActionSpecs do
                if not circleActionSpec.Kill then
                    circleActionSpec.Kill = true
                end
            end
        else
            warn("Car.CircleActionSpecs is nil")
            print(p15)
        end
    end
end

return {
    Init = function(p16)
        local Event2 = p16.Event
        local em2 = p16.em

        Event = Event2
        em = em2
        ScreenGui = p16.ScreenGui
        TrainSystem.Signals.OnCarCreated:Connect(OnCarCreated)
        TrainSystem.Signals.OnCarDestroyed:Connect(OnCarDestroyed)

        function em.glynb6is(p17, p18, spawnName)
            local System = TrainSystem.GetSystemById(p17)

            if not System then
                return nil
            end

            local Car = TrainSystem.GetCarById(System, p18)

            if not Car or not Car.Items[spawnName] then
                return nil
            end

            Car.Items[spawnName]:Destroy()

            if Car.CircleActionSpecs then
                for _, circleActionSpec in Car.CircleActionSpecs do
                    if circleActionSpec.SpawnName == spawnName then
                        circleActionSpec.Kill = true

                        if circleActionSpec.IsMine then
                            PlaySound(LocalPlayer, 1988477690)
                            break
                        end
                        break
                    end
                end
            end

            return true
        end

        function em.syp6md8n(p19, p20, p21)
            local System = TrainSystem.GetSystemById(p19)

            if not System then
                return nil
            end

            local Car = TrainSystem.GetCarById(System, p20)

            if not Car then
                return nil
            end

            OpenRoofDoorRaw(Car, p21)

            return true
        end
    end
}
