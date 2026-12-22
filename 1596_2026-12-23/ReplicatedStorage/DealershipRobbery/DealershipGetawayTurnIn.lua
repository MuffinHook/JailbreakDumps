local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local DealershipRobberyConsts = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyConsts)
local DealershipRobberyUtils = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyUtils)
local DealershipCutsceneHider = require(ReplicatedStorage.DealershipRobbery.DealershipCutsceneHider)
local HudVisibility = require(ReplicatedStorage.App.HudVisibility)
local Eyelids = require(ReplicatedStorage.MansionRobbery.UI.Eyelids)
local AlexChassis = require(ReplicatedStorage.Module.AlexChassis)
local DealershipGetawayClient = require(ReplicatedStorage.DealershipRobbery.DealershipGetawayClient)
local Roact = require(ReplicatedStorage.Roact)
local Maid = require(ReplicatedStorage.Std.Maid)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local GETAWAY_CUTSCENE_ACTION = DealershipRobberyConsts.GETAWAY_CUTSCENE_ACTION
local LocalPlayer = Players.LocalPlayer
local GETAWAY_TURN_IN_FADE_TIME = DealershipRobberyConsts.GETAWAY_TURN_IN_FADE_TIME
local CurrentCamera = workspace.CurrentCamera
local v1 = false
local n1 = 0
local n2 = 0
local v2

local function flatten(p1: vector)
    local vector = Vector3.new(p1.X, 0, p1.Z)

    if vector.Magnitude > 0.001 then
        return vector.Unit
    end

    return Vector3.new(0, 0, 1)
end

local function getRideHeight(model, filterDescendantsInstances: table)
    local BoundingBox, BoundingBox2 = model:GetBoundingBox()
    local v3 = BoundingBox2.Y / 2 - model:GetPivot():ToObjectSpace(BoundingBox).Position.Y
    local raycastParams = RaycastParams.new()

    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = filterDescendantsInstances
    raycastParams.RespectCanCollide = true

    local Position = model:GetPivot().Position
    local raycastResult = workspace:Raycast(Position, Vector3.new(0, -(v3 + 1), 0), raycastParams)
    local v4 = if raycastResult then Position.Y - raycastResult.Position.Y else v3

    return (math.clamp(v4, v3 - 2, v3))
end

local function getFloorY(p2: vector, filterDescendantsInstances: table)
    local raycastParams = RaycastParams.new()

    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = filterDescendantsInstances
    raycastParams.RespectCanCollide = true

    local raycastResult = workspace:Raycast(p2 + Vector3.new(0, 4, 0), Vector3.new(0, -20, 0), raycastParams)

    return raycastResult and raycastResult.Position.Y
end

local function getControls()
    local PlayerModule = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")

    return require(PlayerModule):GetControls()
end

local function sendToServer(p3: number)
    local getawayCutsceneRemote = ReplicatedStorage.DealershipRobbery:FindFirstChild(DealershipRobberyConsts.GETAWAY_CUTSCENE_REMOTE_NAME)

    if getawayCutsceneRemote then
        getawayCutsceneRemote:FireServer(p3)
    end
end

local function playTurnIn()
    if v1 then
        return
    end

    local Character = LocalPlayer.Character
    local v5 = Character and Character:FindFirstChildOfClass("Humanoid")
    local v6 = Character and Character:FindFirstChild("HumanoidRootPart")
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()
    local model = LocalVehiclePacket and LocalVehiclePacket.Model
    local endCutscene = DealershipRobberyUtils.getEndCutscene()
    local t1 = {}
    local _ = { "Door", "CarStart", "CarFinish", "OutsideCamera" }

    for _, name in {} do
        t1[name] = endCutscene and endCutscene:FindFirstChild(name)
    end

    if v5
        and v6
        and model
        and model.PrimaryPart
        and model:HasTag(DealershipRobberyConsts.GETAWAY_TAG_NAME)
        and t1.Door
        and t1.CarStart
        and t1.CarFinish
        and t1.OutsideCamera then
        v1 = true

        local v7 = os.clock()
        local maid = Maid.new()
        local maid2 = Maid.new()
        local v8 = false
        local v9, v11

        local function play()
            LocalPlayer:SetAttribute(DealershipRobberyConsts.GETAWAY_CUTSCENE_ACTIVE_ATTR_NAME, true)
            maid:GiveTask(function()
                LocalPlayer:SetAttribute(DealershipRobberyConsts.GETAWAY_CUTSCENE_ACTIVE_ATTR_NAME, nil)
            end)

            local PlayerModule = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")
            local Controls = require(PlayerModule):GetControls()

            Controls:Disable()
            maid:GiveTask(function()
                Controls:Enable()
            end)
            LocalVehiclePacket.LockMovement = true
            maid:GiveTask(function()
                AlexChassis.StopDriveToPosition(LocalVehiclePacket)
                LocalVehiclePacket.LockMovement = false
            end)
            maid:GiveTask(HudVisibility.pushHide())

            local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

            LocalPlayer:SetAttribute("DisableCircleActions", true)
            maid:GiveTask(function()
                LocalPlayer:SetAttribute("DisableCircleActions", nil)
            end)

            local dealershipCutsceneHider = DealershipCutsceneHider.new(function(p4)
                return p4 == model or p4:IsDescendantOf(model)
            end)

            maid:GiveTask(dealershipCutsceneHider)

            local function hideOthers()
                local Vehicles = workspace:FindFirstChild("Vehicles")

                if Vehicles then
                    dealershipCutsceneHider:hideTree(Vehicles, true)
                end

                dealershipCutsceneHider:hideOtherPlayers()
            end

            local pctClosed, updatePctClosed = Roact.createBinding(0)
            local v12, callback = Roact.createBinding(0)

            if PlayerGui then
                local DealershipTurnInBars = Roact.mount(
                    Roact.createElement("ScreenGui", {
                        ResetOnSpawn = false,
                        IgnoreGuiInset = true,
                        DisplayOrder = 3,
                        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
                        ScreenInsets = Enum.ScreenInsets.None
                    }, {
                        Eyelids = Roact.createElement(Eyelids, {
                            pctClosed = pctClosed
                        }),
                        Fade = Roact.createElement("Frame", {
                            BorderSizePixel = 0,
                            ZIndex = 2,
                            Size = UDim2.fromScale(1, 1),
                            BackgroundColor3 = Color3.new(0, 0, 0),
                            BackgroundTransparency = v12:map(function(p5)
                                return 1 - p5
                            end)
                        })
                    }),
                    PlayerGui,
                    "DealershipTurnInBars"
                )

                maid2:GiveTask(function()
                    Roact.unmount(DealershipTurnInBars)
                end)
            end

            local function easeBinding(p6: string, callback, start: number, goal: number, duration: number, p7)
                local startTime = os.clock()

                p7[p6] = RunService.RenderStepped:Connect(function()
                    local v15 = math.clamp((os.clock() - startTime) / duration, 0, 1)
                    local Value = TweenService:GetValue(v15, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

                    callback(start + (goal - start) * Value)

                    if v15 >= 1 then
                        p7[p6] = nil
                    end
                end)
            end

            local function removeBars()
                updatePctClosed(0)
            end

            local duration = GETAWAY_TURN_IN_FADE_TIME
            local v13 = maid2
            local startTime = os.clock()
            local RenderStepped = RunService.RenderStepped
            local n3 = 0
            local goal = 1
            local fadeName = "fade"

            v13.fade = RenderStepped:Connect(function()
                local v15 = math.clamp((os.clock() - startTime) / duration, 0, 1)
                local Value = TweenService:GetValue(v15, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

                callback(n3 + (goal - n3) * Value)

                if v15 >= 1 then
                    v13[fadeName] = nil
                end
            end)

            local function v16()
                if v12:getValue() < 1 then
                    local callback2 = callback
                    local value = v12:getValue()
                    local duration = GETAWAY_TURN_IN_FADE_TIME
                    local v17 = maid2
                    local startTime = os.clock()
                    local RenderStepped = RunService.RenderStepped
                    local goal = 1
                    local fadeName = "fade"

                    v17.fade = RenderStepped:Connect(function()
                        local v15 = math.clamp((os.clock() - startTime) / duration, 0, 1)
                        local Value = TweenService:GetValue(v15, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

                        callback2(value + (goal - value) * Value)

                        if v15 >= 1 then
                            v17[fadeName] = nil
                        end
                    end)
                    task.wait(GETAWAY_TURN_IN_FADE_TIME)
                end

                updatePctClosed(0)
            end

            v9 = v16

            local function v18()
                local callback2 = callback
                local v19 = maid2
                local startTime = os.clock()
                local RenderStepped = RunService.RenderStepped
                local duration = 0.4
                local n5 = 1
                local goal = 0
                local fadeName = "fade"

                v19.fade = RenderStepped:Connect(function()
                    local v15 = math.clamp((os.clock() - startTime) / duration, 0, 1)
                    local Value = TweenService:GetValue(v15, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

                    callback2(n5 + (goal - n5) * Value)

                    if v15 >= 1 then
                        v19[fadeName] = nil
                    end
                end)
            end

            v11 = v18

            local function startShot()
                CurrentCamera.CameraType = Enum.CameraType.Scriptable

                local startTime = os.clock()

                RunService:BindToRenderStep("DealershipGetawayTurnIn", Enum.RenderPriority.Camera.Value + 1, function()
                    local v20 = math.clamp((os.clock() - startTime) / 6, 0, 1)

                    CurrentCamera.CameraType = Enum.CameraType.Scriptable
                    CurrentCamera.CFrame = t1.OutsideCamera.CFrame
                    CurrentCamera.FieldOfView = v20 * -10 + 30
                end)
            end

            maid:GiveTask(function()
                RunService:UnbindFromRenderStep("DealershipGetawayTurnIn")
                CurrentCamera.FieldOfView = 70

                local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

                if HumanoidRootPart then
                    local v21 = HumanoidRootPart.Position + Vector3.new(0, 2, 0)
                    local LookVector = HumanoidRootPart.CFrame.LookVector
                    local vector = Vector3.new(LookVector.X, 0, LookVector.Z)
                    local v22 = -(if vector.Magnitude > 0.001 then vector.Unit else Vector3.new(0, 0, 1)) * 8

                    CurrentCamera.CFrame = CFrame.lookAt(v21 + v22 + Vector3.new(0, 4, 0), v21)
                end

                CurrentCamera.CameraType = Enum.CameraType.Custom
            end)

            local Door = t1.Door
            local _CFrame = Door.CFrame
            local Size = Door.Size
            local t2 = { Vector3.new(1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1) }
            local vector = Vector3.new(0, 1, 0)

            for _, vector3 in t2 do
                if math.abs(_CFrame:VectorToWorldSpace(vector3).Y) > math.abs(_CFrame:VectorToWorldSpace(vector).Y) then
                    vector = vector3
                end
            end

            local dot = Size:Dot(vector)
            local n4 = 0

            local function setDoorOpen(doorOpen: number)
                n4 = doorOpen

                local v23 = dot * (1 - doorOpen * 0.7)

                Door.Size = Size + vector * (v23 - dot)
                Door.CFrame = _CFrame + Vector3.new(0, 1, 0) * ((dot - v23) / 2)
            end

            local function moveDoor(p8: number, duration: number, p9)
                local v24 = n4
                local startTime = os.clock()

                maid.door = RunService.RenderStepped:Connect(function()
                    local v25 = math.clamp((os.clock() - startTime) / duration, 0, 1)
                    local v26 = v24 + (p8 - v24) * TweenService:GetValue(v25, Enum.EasingStyle.Sine, p9)

                    n4 = v26

                    local v27 = dot * (1 - v26 * 0.7)

                    Door.Size = Size + vector * (v27 - dot)
                    Door.CFrame = _CFrame + Vector3.new(0, 1, 0) * ((dot - v27) / 2)

                    if v25 >= 1 then
                        maid.door = nil
                    end
                end)
            end

            maid:GiveTask(function()
                maid.door = nil
                Door.Size = Size
                Door.CFrame = _CFrame
            end)

            local model2 = model
            local v14 = false

            local function isAborted()
                if v14 then
                    return true
                end

                if v5.Health <= 0 or not Character:IsDescendantOf(workspace) then
                    v14 = true
                elseif not v8 then
                    if not model2:IsDescendantOf(workspace) or VehicleUtils.GetLocalVehicleModel() ~= model2 then
                        v14 = true
                    end
                end

                return v14
            end

            local function waitOrAbort(p10: number)
                local v28 = os.clock() + p10

                while os.clock() < v28 and not isAborted() do
                    task.wait()
                end

                return not isAborted()
            end

            local function run()
                local Out = Enum.EasingDirection.Out
                local v29 = n4
                local startTime = os.clock()
                local RenderStepped = RunService.RenderStepped
                local n6 = 2.2
                local n7 = 1

                maid.door = RenderStepped:Connect(function()
                    local v25 = math.clamp((os.clock() - startTime) / n6, 0, 1)
                    local v26 = v29 + (n7 - v29) * TweenService:GetValue(v25, Enum.EasingStyle.Sine, Out)

                    n4 = v26

                    local v27 = dot * (1 - v26 * 0.7)

                    Door.Size = Size + vector * (v27 - dot)
                    Door.CFrame = _CFrame + Vector3.new(0, 1, 0) * ((dot - v27) / 2)

                    if v25 >= 1 then
                        maid.door = nil
                    end
                end)

                if not waitOrAbort(GETAWAY_TURN_IN_FADE_TIME) then
                    return
                end

                local v30 = os.clock()

                while n2 < v7 do
                    if os.clock() - v30 > 3 or not waitOrAbort(0) then
                        return
                    end

                    task.wait()
                end

                local v31 = v2
                local filterDescendantsInstances = { model2 }

                for _, player in Players:GetPlayers() do
                    table.insert(filterDescendantsInstances, player.Character)
                end

                local rideHeight = getRideHeight(model2, filterDescendantsInstances)
                local Position = v31.Position
                local raycastParams = RaycastParams.new()

                raycastParams.FilterType = Enum.RaycastFilterType.Exclude
                raycastParams.FilterDescendantsInstances = filterDescendantsInstances
                raycastParams.RespectCanCollide = true

                local raycastResult = workspace:Raycast(
                    Position + Vector3.new(0, 4, 0),
                    Vector3.new(0, -20, 0),
                    raycastParams
                )
                local v32 = raycastResult and raycastResult.Position.Y
                local cframe = if v32 then v31.Rotation + Vector3.new(v31.X, v32 + rideHeight, v31.Z) else v31
                local t3 = {}

                for _, player in Players:GetPlayers() do
                    if player ~= LocalPlayer and player.Character then
                        for _, descendant in player.Character:GetDescendants() do
                            if descendant:IsA("BasePart") then
                                t3[descendant] = descendant.CanCollide
                                descendant.CanCollide = false
                            end
                        end
                    end
                end

                maid:GiveTask(function()
                    for key, canCollide in t3 do
                        key.CanCollide = canCollide
                    end
                end)

                local CarFinishPosition = t1.CarFinish.Position
                local v33 = CarFinishPosition - t1.CarStart.Position
                local vector2 = Vector3.new(v33.X, 0, v33.Z)
                local v34 = if vector2.Magnitude > 0.001 then vector2.Unit else Vector3.new(0, 0, 1)

                model2:PivotTo(cframe)

                for _, descendant in model2:GetDescendants() do
                    if descendant:IsA("BasePart") then
                        descendant.AssemblyLinearVelocity = v34 * 14
                        descendant.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                    end
                end

                AlexChassis.DriveToPosition(LocalVehiclePacket, CarFinishPosition, {
                    arrivalRadius = 1,
                    maxSpeed = 14
                })

                local Vehicles = workspace:FindFirstChild("Vehicles")

                if Vehicles then
                    dealershipCutsceneHider:hideTree(Vehicles, true)
                end

                dealershipCutsceneHider:hideOtherPlayers()
                updatePctClosed(0.3)
                startShot()

                local v35 = DealershipGetawayClient.takeMusic(model2)

                if v35 then
                    maid:GiveTask(v35)
                    TweenService:Create(
                        v35,
                        TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 1),
                        {
                            Volume = 0
                        }
                    ):Play()
                end

                local callback3 = callback
                local duration = GETAWAY_TURN_IN_FADE_TIME
                local v36 = maid2
                local startTime2 = os.clock()
                local RenderStepped2 = RunService.RenderStepped
                local n8 = 1
                local goal = 0
                local fadeName = "fade"

                v36.fade = RenderStepped2:Connect(function()
                    local v15 = math.clamp((os.clock() - startTime2) / duration, 0, 1)
                    local Value = TweenService:GetValue(v15, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

                    callback3(n8 + (goal - n8) * Value)

                    if v15 >= 1 then
                        v36[fadeName] = nil
                    end
                end)

                local _, BoundingBox = model2:GetBoundingBox()
                local v37 = os.clock()

                while true do
                    if not waitOrAbort(0) then
                        return
                    end

                    if (model2:GetPivot().Position - v34 * (BoundingBox.Z / 2) - Door.Position):Dot(v34) > 1
                        or os.clock() - v37 > 4.5 then
                        break
                    end

                    task.wait()
                end

                local InOut = Enum.EasingDirection.InOut
                local v38 = n4
                local startTime3 = os.clock()
                local RenderStepped3 = RunService.RenderStepped
                local n9 = 3.2
                local n10 = 0

                maid.door = RenderStepped3:Connect(function()
                    local v25 = math.clamp((os.clock() - startTime3) / n9, 0, 1)
                    local v26 = v38 + (n10 - v38) * TweenService:GetValue(v25, Enum.EasingStyle.Sine, InOut)

                    n4 = v26

                    local v27 = dot * (1 - v26 * 0.7)

                    Door.Size = Size + vector * (v27 - dot)
                    Door.CFrame = _CFrame + Vector3.new(0, 1, 0) * ((dot - v27) / 2)

                    if v25 >= 1 then
                        maid.door = nil
                    end
                end)

                if not waitOrAbort(2.45) then
                    return
                end

                local callback2 = callback
                local value = v12:getValue()
                local v39 = maid2
                local startTime4 = os.clock()
                local RenderStepped4 = RunService.RenderStepped
                local n11 = 0.6
                local goal2 = 1
                local v40 = "fade"

                v39.fade = RenderStepped4:Connect(function()
                    local v15 = math.clamp((os.clock() - startTime4) / n11, 0, 1)
                    local Value = TweenService:GetValue(v15, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

                    callback2(value + (goal2 - value) * Value)

                    if v15 >= 1 then
                        v39[v40] = nil
                    end
                end)

                if not waitOrAbort(0.6) then
                    return
                end

                updatePctClosed(0)
                waitOrAbort(1)
            end

            run()
        end

        local v10, v41 = DealershipRobberyUtils.runWithTimeout(play, DealershipRobberyConsts.GETAWAY_TURN_IN_MAX_TIME)

        if not v10 then
            warn("[DealershipGetaway] turn-in error: " .. tostring(v41))
        end

        if v9 then
            DealershipRobberyUtils.runWithTimeout(v9, GETAWAY_TURN_IN_FADE_TIME + 1)
        end

        v8 = true

        local TurnInDone = GETAWAY_CUTSCENE_ACTION.TurnInDone
        local getawayCutsceneRemote = ReplicatedStorage.DealershipRobbery:FindFirstChild(DealershipRobberyConsts.GETAWAY_CUTSCENE_REMOTE_NAME)

        if getawayCutsceneRemote then
            getawayCutsceneRemote:FireServer(TurnInDone)
        end

        task.wait(0.5)

        local startTime = os.clock()

        while n1 < v7 and os.clock() - startTime < 5 do
            task.wait()
        end

        DealershipRobberyUtils.cleanUpSafely(maid)

        if v11 and pcall(v11) then
            task.wait(0.4)
        end

        DealershipRobberyUtils.cleanUpSafely(maid2)
        v1 = false
    else
        warn("[DealershipGetaway] turn-in: missing the character, the car or EndCutscene parts")

        local TurnInDone = GETAWAY_CUTSCENE_ACTION.TurnInDone
        local getawayCutsceneRemote = ReplicatedStorage.DealershipRobbery:FindFirstChild(DealershipRobberyConsts.GETAWAY_CUTSCENE_REMOTE_NAME)

        if getawayCutsceneRemote then
            getawayCutsceneRemote:FireServer(TurnInDone)
        end
    end
end

local DealershipGetawayTurnIn = {}

function DealershipGetawayTurnIn.isActive()
    return v1
end

function DealershipGetawayTurnIn.init()
    ReplicatedStorage.DealershipRobbery:WaitForChild(DealershipRobberyConsts.GETAWAY_CUTSCENE_REMOTE_NAME).OnClientEvent:Connect(function(p11, p12)
        if p11 == GETAWAY_CUTSCENE_ACTION.TurnIn then
            task.spawn(playTurnIn)
        elseif p11 == GETAWAY_CUTSCENE_ACTION.TurnInPlaced then
            if typeof(p12) == "CFrame" then
                v2 = p12
                n2 = os.clock()
            end
        elseif p11 == GETAWAY_CUTSCENE_ACTION.TurnInFinished then
            n1 = os.clock()
        end
    end)
end

return DealershipGetawayTurnIn
