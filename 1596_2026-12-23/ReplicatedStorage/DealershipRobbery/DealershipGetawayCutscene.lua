local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local DealershipRobberyConsts = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyConsts)
local DealershipRobberyUtils = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyUtils)
local DealershipCutsceneHider = require(ReplicatedStorage.DealershipRobbery.DealershipCutsceneHider)
local HudVisibility = require(ReplicatedStorage.App.HudVisibility)
local DoorUtils = require(ReplicatedStorage.Door2.DoorUtils)
local CamShaker = require(ReplicatedStorage.Game.CamShaker.CamShaker)
local Eyelids = require(ReplicatedStorage.MansionRobbery.UI.Eyelids)
local AlexChassis = require(ReplicatedStorage.Module.AlexChassis)
local Roact = require(ReplicatedStorage.Roact)
local Audio = require(ReplicatedStorage.Std.Audio)
local Maid = require(ReplicatedStorage.Std.Maid)
local PartUtils = require(ReplicatedStorage.Std.PartUtils)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local GETAWAY_CUTSCENE_ACTION = DealershipRobberyConsts.GETAWAY_CUTSCENE_ACTION
local LocalPlayer = Players.LocalPlayer
local v1 = DealershipRobberyConsts.GETAWAY_CUTSCENE_MAX_TIME + 5
local v2 = DealershipRobberyConsts.GLASS_CUT_DURATION * 1.15
local _ = {
    Cut = "Cut",
    Rumble = "Rumble",
    Fall = "Fall",
    Land = "Land"
}
local CurrentCamera = workspace.CurrentCamera
local v3 = false

local function easeInOut(p1: number)
    p1 = math.clamp(p1, 0, 1)

    return p1 * p1 * (3 - p1 * 2)
end

local function smoothDamp(p2: vector, p3: vector, p4: vector, p5: number, p6: number)
    local v4 = 2 / math.max(p5, 0.001)
    local v5 = v4 * p6
    local v6 = 1 / (v5 + 1 + v5 * 0.48 * v5 + v5 * 0.235 * v5 * v5)
    local v7 = p2 - p4
    local v8 = (p3 + v7 * v4) * p6

    return p4 + (v7 + v8) * v6, (p3 - v8 * v4) * v6
end

local function makeSpline(list: table)
    local t1 = { 0 }

    for i = 2, #list do
        t1[i] = t1[i - 1] + (list[i] - list[i - 1]).Magnitude
    end

    local v9 = t1[#list]

    return function(p7: number)
        if v9 < 0.001 or #list == 1 then
            return list[#list]
        end

        local v10 = math.clamp(p7, 0, 1) * v9
        local n2 = 1

        while n2 < #list - 1 and t1[n2 + 1] < v10 do
            n2 += 1
        end

        local v11 = t1[n2 + 1] - t1[n2]
        local v12 = if v11 > 0.001 then (v10 - t1[n2]) / v11 else 1
        local v13 = list[math.max(n2 - 1, 1)]
        local v14 = list[n2]
        local v15 = list[n2 + 1]
        local v16 = list[math.min(n2 + 2, #list)]
        local v17 = v12 * v12
        local v18 = v17 * v12

        return (v14 * 2 + (v15 - v13) * v12 + (v13 * 2 - v14 * 5 + v15 * 4 - v16) * v17 + (v14 * 3 - v13 - v15 * 3 + v16) * v18) * 0.5
    end
end

local function flatten(p8: vector)
    local vector = Vector3.new(p8.X, 0, p8.Z)

    if vector.Magnitude > 0.001 then
        return vector.Unit
    end

    return Vector3.new(0, 0, 1)
end

local function getFlatFrame(pivot: CFrame, position: vector)
    local LookVector = pivot.LookVector
    local vector = Vector3.new(LookVector.X, 0, LookVector.Z)
    local v19 = if vector.Magnitude > 0.001 then vector.Unit else Vector3.new(0, 0, 1)

    return CFrame.lookAt(position, position + v19)
end

local function getUnoccludedCameraPos(origin: vector, p9: vector, filterDescendantsInstances: table)
    local direction = p9 - origin

    if direction.Magnitude < 0.001 then
        return p9
    end

    local raycastParams = RaycastParams.new()

    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = filterDescendantsInstances
    raycastParams.IgnoreWater = true
    raycastParams.RespectCanCollide = true

    local raycastResult = workspace:Raycast(origin, direction, raycastParams)

    if not raycastResult then
        return p9
    end

    return raycastResult.Position - direction.Unit * 1.5
end

local function getUpAxisIndex(pivot: CFrame)
    local t2 = { pivot.XVector, pivot.YVector, pivot.ZVector }
    local n3 = 1
    local n4 = -1

    for v20, value in t2 do
        local v21 = math.abs((value:Dot(Vector3.new(0, 1, 0))))

        if n4 < v21 then
            n3 = v20
            n4 = v21
        end
    end

    return n3
end

local function getUpAxis(pivot: CFrame, p10: number)
    local upAxis = ({ pivot.XVector, pivot.YVector, pivot.ZVector })[p10]

    if upAxis.Y < 0 then
        return -upAxis
    end

    return upAxis
end

local function getControls()
    local PlayerModule = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")

    return require(PlayerModule):GetControls()
end

local function findOwnCar()
    local Vehicles = workspace:FindFirstChild("Vehicles")

    if not Vehicles then
        return nil
    end

    for _, child in Vehicles:GetChildren() do
        if child:HasTag(DealershipRobberyConsts.GETAWAY_TAG_NAME)
            and DealershipRobberyUtils.getGetawayOwnerId(child) == LocalPlayer.UserId
            and not DealershipRobberyUtils.getGetawayDisabled(child)
            and child:FindFirstChild("Seat") then
            return child
        end
    end

    return nil
end

local function addLaserTrail(parent, position: vector, lifetime: number, maid)
    local Size = parent.Size
    local vector = if Size.Y <= Size.X and Size.X >= Size.Z then Vector3.new(1, 0, 0) elseif Size.Y >= Size.Z then Vector3.new(0, 1, 0) else Vector3.new(0, 0, 1)

    if parent.CFrame:VectorToWorldSpace(vector).Y < 0 then
        vector = -vector
    end

    local v22 = vector * (math.max(Size.X, Size.Y, Size.Z) / 2 + 0.05)
    local v23 = parent.Position - position
    local vector3 = Vector3.new(v23.X, 0, v23.Z)
    local vector2 = if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.new(0, 0, 1)
    local v24 = parent.CFrame:VectorToObjectSpace(vector2) * 0.3
    local Attachment = Instance.new("Attachment")

    Attachment.Position = v22 + v24
    Attachment.Parent = parent
    maid:GiveTask(Attachment)

    local Attachment2 = Instance.new("Attachment")

    Attachment2.Position = v22 - v24
    Attachment2.Parent = parent
    maid:GiveTask(Attachment2)

    local Trail = Instance.new("Trail")

    Trail.Attachment0 = Attachment
    Trail.Attachment1 = Attachment2
    Trail.Color = ColorSequence.new(Color3.fromRGB(255, 120, 60))
    Trail.LightEmission = 1
    Trail.Lifetime = lifetime
    Trail.MinLength = 0
    Trail.Transparency = NumberSequence.new(0, 0.3)
    Trail.Parent = parent
    maid:GiveTask(Trail)
end

local function sendToServer(p11: number)
    local getawayCutsceneRemote = ReplicatedStorage.DealershipRobbery:FindFirstChild(DealershipRobberyConsts.GETAWAY_CUTSCENE_REMOTE_NAME)

    if getawayCutsceneRemote then
        getawayCutsceneRemote:FireServer(p11)
    end
end

local n1 = 0

local function playCutscene()
    if v3 then
        return
    end

    local Character = LocalPlayer.Character
    local v25 = Character and Character:FindFirstChildOfClass("Humanoid")
    local v26 = Character and Character:FindFirstChild("HumanoidRootPart")
    local startCutscene = DealershipRobberyUtils.getStartCutscene()
    local t3 = {}
    local _ = { "Floor", "Lasers", "VaultDoor", "FallenBase", "PlayerStart", "Center", "Ceiling", "Fog", "Dust" }

    for _, name in {} do
        t3[name] = startCutscene and startCutscene:FindFirstChild(name)
    end

    if v25 and v26 and startCutscene and t3.Floor and t3.Lasers and t3.VaultDoor then
        if t3.FallenBase and t3.PlayerStart and t3.Center then
            v3 = true

            local maid = Maid.new()
            local maid2 = Maid.new()

            maid:GiveTask(maid2)

            local v27 = false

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

                local ownCar

                if t3.Fog then
                    maid:GiveTask(PartUtils.setPropertyWithRollback(t3.Fog, "CanCollide", false))
                    maid:GiveTask(PartUtils.setPropertyWithRollback(t3.Fog, "Transparency", 1))
                end

                maid2:GiveTask(HudVisibility.pushHide())

                local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
                local v29 = PlayerGui and Audio.ObjectLocal(PlayerGui, 6856220034, {
                    Looped = true,
                    Volume = 0,
                    DoNotPlay = true
                })
                local v30 = PlayerGui and Audio.ObjectLocal(PlayerGui, 6856328387, {
                    Volume = 0.9,
                    DoNotPlay = true
                })
                local v31 = PlayerGui and Audio.ObjectLocal(PlayerGui, 9116546593, {
                    Volume = 1,
                    DoNotPlay = true
                })
                local _ = { v29, v30, v31 }

                for _, v38 in {} do
                    if v38 then
                        maid:GiveTask(v38)
                    end
                end

                local sounds = {}

                for _, descendant in t3.Lasers:GetDescendants() do
                    if descendant:IsA("BasePart") then
                        local sound = Audio.ObjectLocal(descendant, DealershipRobberyConsts.GLASS_CUT_SOUND, {
                            Volume = 0.4,
                            EmitterSize = 5,
                            Looped = true,
                            DoNotPlay = true
                        })

                        if sound then
                            maid:GiveTask(sound)
                            table.insert(sounds, sound)
                        end
                    end
                end

                LocalPlayer:SetAttribute("DisableCircleActions", true)
                maid2:GiveTask(function()
                    LocalPlayer:SetAttribute("DisableCircleActions", nil)
                end)

                local dealershipCutsceneHider = DealershipCutsceneHider.new(function(p12)
                    return ownCar ~= nil and (p12 == ownCar or p12:IsDescendantOf(ownCar))
                end)

                maid2:GiveTask(dealershipCutsceneHider)

                local Vehicles = workspace:FindFirstChild("Vehicles")

                if Vehicles then
                    dealershipCutsceneHider:hideTree(Vehicles, true)
                end

                dealershipCutsceneHider:hideOtherPlayers()

                local pctClosed, updatePctClosed = Roact.createBinding(0)

                if PlayerGui then
                    local DealershipCutsceneBars = Roact.mount(
                        Roact.createElement("ScreenGui", {
                            ResetOnSpawn = false,
                            IgnoreGuiInset = true,
                            DisplayOrder = 3,
                            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
                            ScreenInsets = Enum.ScreenInsets.None
                        }, {
                            Eyelids = Roact.createElement(Eyelids, {
                                pctClosed = pctClosed
                            })
                        }),
                        PlayerGui,
                        "DealershipCutsceneBars"
                    )

                    maid:GiveTask(function()
                        Roact.unmount(DealershipCutsceneBars)
                    end)
                end

                local function easeBarsTo(goal: number)
                    local value = pctClosed:getValue()
                    local startTime = os.clock()

                    maid.barsEase = RunService.RenderStepped:Connect(function()
                        local v39 = math.clamp((os.clock() - startTime) / 0.6, 0, 1)
                        local Value = TweenService:GetValue(v39, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

                        updatePctClosed(value + (goal - value) * Value)

                        if v39 >= 1 then
                            maid.barsEase = nil
                        end
                    end)
                end

                local value = pctClosed:getValue()
                local startTime = os.clock()
                local RenderStepped = RunService.RenderStepped
                local goal = 0.3

                maid.barsEase = RenderStepped:Connect(function()
                    local v39 = math.clamp((os.clock() - startTime) / 0.6, 0, 1)
                    local Value = TweenService:GetValue(v39, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

                    updatePctClosed(value + (goal - value) * Value)

                    if v39 >= 1 then
                        maid.barsEase = nil
                    end
                end)

                local directName = "direct"
                local CFramePosition = CurrentCamera.CFrame.Position
                local v32 = CFramePosition + CurrentCamera.CFrame.LookVector * 10
                local upVector = Vector3.new(0, 1, 0)
                local v33 = Vector3.new(0, 0, 0)
                local v34 = Vector3.new(0, 0, 0)
                local n5 = 0.25
                local n6 = 0.25
                local n7 = 0
                local fieldOfView
                local FieldOfView = CurrentCamera.FieldOfView

                local function v40()
                    return CFramePosition, v32, nil
                end

                CurrentCamera.CameraType = Enum.CameraType.Scriptable
                RunService:BindToRenderStep("DealershipGetawayCutscene", Enum.RenderPriority.Camera.Value + 1, function(dt)
                    local v41, v42, v43 = v40()

                    if directName == "smooth" then
                        local v44 = CFramePosition
                        local v45 = v33
                        local v46 = n5
                        local v47 = 2 / math.max(v46, 0.001)
                        local v48 = v47 * dt
                        local v49 = 1 / (v48 + 1 + v48 * 0.48 * v48 + v48 * 0.235 * v48 * v48)
                        local v50 = v44 - v41
                        local v51 = (v45 + v50 * v47) * dt
                        local v52 = v41 + (v50 + v51) * v49
                        local v53 = (v45 - v51 * v47) * v49

                        CFramePosition = v52
                        v33 = v53

                        local v54 = v32
                        local v55 = v34
                        local v56 = n6
                        local v57 = 2 / math.max(v56, 0.001)
                        local v58 = v57 * dt
                        local v59 = 1 / (v58 + 1 + v58 * 0.48 * v58 + v58 * 0.235 * v58 * v58)
                        local v60 = v54 - v42
                        local v61 = (v55 + v60 * v57) * dt
                        local v62 = v42 + (v60 + v61) * v59
                        local v63 = (v55 - v61 * v57) * v59

                        v32 = v62
                        v34 = v63
                    else
                        CFramePosition = v41
                        v32 = v42
                    end

                    upVector = v43 or Vector3.new(0, 1, 0)

                    local cframe = CFrame.lookAt(CFramePosition, v32, upVector)

                    if fieldOfView then
                        CurrentCamera.FieldOfView = fieldOfView
                    end

                    if directName == "blend" then
                        local v64 = (os.clock() - n7) / 0.7
                        local v65 = math.clamp(v64, 0, 1)
                        local alpha = v65 * v65 * (3 - v65 * 2)

                        CurrentCamera.CFrame = cframe:Lerp(CurrentCamera.CFrame, alpha)
                    else
                        CurrentCamera.CameraType = Enum.CameraType.Scriptable
                        CurrentCamera.CFrame = cframe
                    end
                end)
                maid:GiveTask(function()
                    RunService:UnbindFromRenderStep("DealershipGetawayCutscene")

                    local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

                    if directName ~= "blend" and HumanoidRootPart then
                        local v66 = HumanoidRootPart.Position + Vector3.new(0, 2, 0)
                        local LookVector = HumanoidRootPart.CFrame.LookVector
                        local vector = Vector3.new(LookVector.X, 0, LookVector.Z)
                        local v67 = -(if vector.Magnitude > 0.001 then vector.Unit else Vector3.new(0, 0, 1)) * 12

                        CurrentCamera.CFrame = CFrame.lookAt(v66 + v67 + Vector3.new(0, 4, 0), v66)
                    end

                    CurrentCamera.CameraType = Enum.CameraType.Custom

                    if fieldOfView then
                        CurrentCamera.FieldOfView = FieldOfView
                    end
                end)

                local function setFieldOfView(fieldOfView2: number?)
                    if fieldOfView2 and not fieldOfView then
                        FieldOfView = CurrentCamera.FieldOfView
                    elseif not fieldOfView2 and fieldOfView then
                        CurrentCamera.FieldOfView = FieldOfView
                    end

                    fieldOfView = fieldOfView2
                end

                local camShaker

                local function getShaker()
                    if not camShaker then
                        camShaker = CamShaker.new(Enum.RenderPriority.Camera.Value + 2, function(p13)
                            CurrentCamera.CFrame *= p13
                        end)
                        camShaker:Start()
                        maid:GiveTask(function()
                            camShaker:Stop()
                        end)
                    end

                    return camShaker
                end

                local function shake(p14)
                    getShaker():Shake(p14)
                end

                local Floor = t3.Floor
                local Lasers = t3.Lasers
                local VaultDoor = t3.VaultDoor
                local Pivot = Floor:GetPivot()
                local Pivot2 = Lasers:GetPivot()

                maid:GiveTask(function()
                    Floor:PivotTo(Pivot)
                    Lasers:PivotTo(Pivot2)
                    DoorUtils.setOpen(VaultDoor, false)
                end)

                local t4 = {}

                for _, descendant2 in startCutscene:GetDescendants() do
                    local v68 = descendant2:IsA("ParticleEmitter") and descendant2:GetAttribute("DustCue")

                    if type(v68) == "string" then
                        t4[v68] = t4[v68] or {}
                        table.insert(t4[v68], descendant2)

                        local Enabled = descendant2.Enabled

                        descendant2.Enabled = false
                        maid:GiveTask(function()
                            descendant2.Enabled = Enabled
                        end)
                    end
                end

                local function startDust(p15: string)
                    for _, v69 in t4[p15] or {} do
                        v69.Enabled = true

                        local DustEmitCount = v69:GetAttribute("DustEmitCount")

                        if type(DustEmitCount) == "number" and DustEmitCount >= 1 then
                            v69:Emit(DustEmitCount)
                        end
                    end
                end

                local function stopDust(p16: string)
                    for _, v70 in t4[p16] or {} do
                        v70.Enabled = false
                    end
                end

                local v35 = false
                local v36 = false

                local function isAborted()
                    if v36 then
                        return true
                    end

                    if v25.Health <= 0 or not Character:IsDescendantOf(workspace) then
                        v36 = true
                    elseif ownCar then
                        if not ownCar:IsDescendantOf(workspace) or v35 and VehicleUtils.GetLocalVehicleModel() ~= ownCar then
                            v36 = true
                        end
                    elseif v35 and VehicleUtils.GetLocalVehicleModel() ~= ownCar then
                        v36 = true
                    end

                    return v36
                end

                local function waitOrAbort(p17: number)
                    local v71 = os.clock() + p17

                    while os.clock() < v71 and not isAborted() do
                        task.wait()
                    end

                    return not isAborted()
                end

                local v37

                local function run()
                    ownCar = findOwnCar()

                    local v72 = os.clock()

                    while not ownCar and os.clock() - v72 < 6 and not isAborted() do
                        task.wait(0.1)
                        ownCar = findOwnCar()
                    end

                    if not ownCar then
                        warn("[DealershipGetaway] cutscene: no car to get in")

                        return
                    end

                    dealershipCutsceneHider:showTree(ownCar)

                    local v73 = ownCar
                    local _CFrame = t3.PlayerStart.CFrame
                    local BoundingBox, BoundingBox2 = VaultDoor:GetBoundingBox()
                    local BoundingBoxPosition = BoundingBox.Position
                    local v74 = BoundingBoxPosition + Vector3.new(0, BoundingBox2.Y * 0.15, 0)
                    local worldPoint = _CFrame:PointToWorldSpace(Vector3.new(0, -1.8, 9))

                    CFramePosition = worldPoint
                    v32 = v74

                    local function v86()
                        return worldPoint, v74, nil
                    end

                    v40 = v86

                    if not waitOrAbort(0.8) then
                        return
                    end

                    DoorUtils.setOpen(VaultDoor, true)

                    if not waitOrAbort((DoorUtils.getDuration(VaultDoor) or 3) * 0.75) then
                        return
                    end

                    local Pivot3 = v73:GetPivot()
                    local ExtentsSize = v73:GetExtentsSize()
                    local BoundingBox3, BoundingBox4 = v73:GetBoundingBox()
                    local v75 = BoundingBox3.Y - BoundingBox4.Y * 0.5
                    local goal = Vector3.new(Pivot3.X, v75 + BoundingBox4.Y * 0.5, Pivot3.Z)
                    local Seat = v73.Seat
                    local filterDescendantsInstances = { v73, Character, Floor, Lasers }

                    if Vehicles then
                        table.insert(filterDescendantsInstances, Vehicles)
                    end

                    local function getAngleOf(point: vector)
                        local localPoint = Pivot3:PointToObjectSpace(point)

                        return (math.atan2(-localPoint.X, -localPoint.Z))
                    end

                    local function getOrbitPos(p18: number, p19: number, p20: number)
                        local v87 = (Pivot3 * CFrame.Angles(0, p18, 0)).LookVector * p19

                        return (Vector3.new(Pivot3.X + v87.X, v75 + p20, Pivot3.Z + v87.Z))
                    end

                    local v76 = ExtentsSize.X * 0.5
                    local v77 = ExtentsSize.Z * 0.5
                    local x = v76 + 3
                    local v78 = v77 + 3
                    local localPoint = Pivot3:PointToObjectSpace(v26.Position)
                    local localPoint2 = Pivot3:PointToObjectSpace(Seat.Position)
                    local t5 = {}

                    if localPoint.X > -v76 then
                        local z = if localPoint.Z < 0 then -v78 else v78

                        if v76 < localPoint.X then
                            table.insert(t5, (Vector3.new(x, 0, z)))
                        end

                        table.insert(t5, (Vector3.new(-x, 0, z)))
                    end

                    table.insert(t5, (Vector3.new(-x, 0, localPoint2.Z)))

                    local t6 = { v26.Position }

                    for _, point in t5 do
                        local worldPoint2 = Pivot3:PointToWorldSpace(point)

                        table.insert(t6, (Vector3.new(worldPoint2.X, v26.Position.Y, worldPoint2.Z)))
                    end

                    local t7 = { t6[1] }

                    for i = 2, #t6 - 1 do
                        local v88 = t6[i] - t6[i - 1]
                        local v89 = t6[i + 1] - t6[i]
                        local v90 = math.min(4, v88.Magnitude * 0.45, v89.Magnitude * 0.45)

                        if v90 < 0.1 then
                            table.insert(t7, t6[i])
                        else
                            local start = t6[i] - v88.Unit * v90
                            local v91 = t6[i] + v89.Unit * v90

                            for j = 0, 8 do
                                local alpha = j / 8

                                table.insert(t7, start:Lerp(t6[i], alpha):Lerp(t6[i]:Lerp(v91, alpha), alpha))
                            end
                        end
                    end

                    table.insert(t7, t6[#t6])

                    local n8 = 0

                    for i = 2, #t7 do
                        n8 += (t7[i] - t7[i - 1]).Magnitude
                    end

                    local v79 = n8 / math.max(v25.WalkSpeed, 8)
                    local LookVector = BoundingBox.LookVector
                    local v80 = if (_CFrame.Position - BoundingBoxPosition):Dot(LookVector) >= 0 then 1 else -1
                    local v81 = math.max(v77, v76)
                    local v82 = BoundingBoxPosition - LookVector * v80 * 4
                    local point2 = Vector3.new(v82.X, v75 + 8, v82.Z)
                    local localPoint3 = Pivot3:PointToObjectSpace(point2)
                    local angle = math.atan2(-localPoint3.X, -localPoint3.Z)

                    if angle > 0 then
                        angle -= 6.283185307179586
                    end

                    local list = { CFramePosition, point2 }
                    local count = math.max(2, (math.ceil(math.abs(0.6981317007977318 - angle) / 0.3490658503988659)))

                    for i = 1, count do
                        local v92 = i / count
                        local v93 = angle + (0.6981317007977318 - angle) * v92
                        local v94 = (v93 - -0.5235987755982988) / 1.2217304763960306
                        local v95 = math.clamp(v94, 0, 1)
                        local v96 = v95 * v95 * (3 - v95 * 2)
                        local v97 = v92 / 0.3
                        local v98 = math.clamp(v97, 0, 1)
                        local v99 = v98 * v98 * (3 - v98 * 2)
                        local v100 = v81 + 7 + -2 * v96
                        local v101 = 8 + 5 * v99

                        v101 += (1.3 - v101) * v96

                        local v102 = (Pivot3 * CFrame.Angles(0, v93, 0)).LookVector * v100
                        local vector = Vector3.new(Pivot3.X + v102.X, v75 + v101, Pivot3.Z + v102.Z)

                        table.insert(
                            list,
                            (getUnoccludedCameraPos(
                                Vector3.new(goal.X, vector.Y, goal.Z),
                                vector,
                                filterDescendantsInstances
                            ))
                        )
                    end

                    local spline = makeSpline(list)
                    local duration = math.max(v79 + 0.3 + 1 + 0.3, 4.5)
                    local v83 = os.clock()
                    local start = v32

                    directName = "smooth"
                    v33 = Vector3.new(0, 0, 0)
                    v34 = Vector3.new(0, 0, 0)
                    n5 = 0.25
                    n6 = 0.25

                    local function v103()
                        local alpha = (os.clock() - v83) / duration
                        local v104 = alpha / 0.4
                        local v105 = math.clamp(v104, 0, 1)
                        local v106 = start:Lerp(goal, v105 * v105 * (3 - v105 * 2))
                        local clampedAlpha = math.clamp(alpha, 0, 1)

                        return spline(clampedAlpha * clampedAlpha * (3 - clampedAlpha * 2)), v106, nil
                    end

                    v40 = v103

                    local function getFlatDistance(p21: vector)
                        local v107 = p21 - v26.Position

                        return Vector2.new(v107.X, v107.Z).Magnitude
                    end

                    local v84 = os.clock()
                    local n9 = 1
                    local n10 = 0
                    local v85 = false

                    maid.walkFinished = v25.MoveToFinished:Connect(function()
                        if n10 == #t7 then
                            v85 = true
                        end
                    end)

                    while os.clock() - v84 < v79 + 2 and not isAborted() do
                        while n9 < #t7 do
                            local v108 = t7[n9] - v26.Position

                            if not (Vector2.new(v108.X, v108.Z).Magnitude < 2.5) then
                                break
                            end

                            n9 += 1
                        end

                        if v85 then
                            break
                        end

                        if n10 == #t7 then
                            local v109 = t7[n10] - v26.Position

                            if Vector2.new(v109.X, v109.Z).Magnitude < 1 then
                                break
                            end
                        end

                        if n9 ~= n10 then
                            n10 = n9
                            v25:MoveTo(t7[n9])
                        end

                        task.wait()
                    end

                    if not isAborted() then
                        maid.walkFinished = nil
                        v25:Move(Vector3.new(0, 0, 0))
                        v25:MoveTo(v26.Position)

                        local AutoRotate = v25.AutoRotate

                        v25.AutoRotate = false
                        maid:GiveTask(function()
                            v25.AutoRotate = AutoRotate
                        end)

                        local Rotation = v26.CFrame.Rotation
                        local RightVector = Pivot3.RightVector
                        local vector = Vector3.new(RightVector.X, 0, RightVector.Z)
                        local v110 = if vector.Magnitude > 0.001 then vector.Unit else Vector3.new(0, 0, 1)
                        local cframe2 = CFrame.lookAt(Vector3.new(0, 0, 0), v110)
                        local v111 = os.clock()

                        maid.faceDoor = RunService.PreSimulation:Connect(function()
                            local v112 = (os.clock() - v111) / 0.3
                            local v113 = math.clamp(v112, 0, 1)
                            local alpha = v113 * v113 * (3 - v113 * 2)

                            v26.CFrame = CFrame.new(v26.Position) * Rotation:Lerp(cframe2, alpha)

                            if alpha >= 1 then
                                maid.faceDoor = nil
                            end
                        end)

                        if waitOrAbort(1.3) then
                            maid.faceDoor = nil
                            maid:GiveTask(VehicleUtils.OnVehicleEntered:Connect(function(p22, p23)
                                if not p23 and p22.Model == v73 then
                                    v37 = p22
                                end
                            end))
                            LocalPlayer:SetAttribute("SkipVehicleEnterCameraTransition", true)
                            maid:GiveTask(function()
                                LocalPlayer:SetAttribute("SkipVehicleEnterCameraTransition", nil)
                            end)

                            local Enter = GETAWAY_CUTSCENE_ACTION.Enter
                            local getawayCutsceneRemote = ReplicatedStorage.DealershipRobbery:FindFirstChild(DealershipRobberyConsts.GETAWAY_CUTSCENE_REMOTE_NAME)

                            if getawayCutsceneRemote then
                                getawayCutsceneRemote:FireServer(Enter)
                            end

                            local v114 = os.clock()

                            while not v37 and os.clock() - v114 < 4 and not isAborted() do
                                task.wait()
                            end

                            if not v37 then
                                warn("[DealershipGetaway] cutscene: failed to get in the car")
                            else
                                v35 = true

                                local v115 = v37

                                v115.LockMovement = true
                                maid:GiveTask(function()
                                    v115.LockMovement = false
                                end)
                                DoorUtils.setOpen(VaultDoor, false)

                                local v116 = duration - (os.clock() - v83)

                                if waitOrAbort(math.max(v116, 0) + 1) then
                                    local Ceiling = t3.Ceiling

                                    if Ceiling then
                                        dealershipCutsceneHider:hideTree(Ceiling)
                                    end

                                    local v117 = t3.Center.Position + Vector3.new(0, 28, 0)
                                    local LookVector2 = v73:GetPivot().LookVector
                                    local vector = Vector3.new(LookVector2.X, 0, LookVector2.Z)
                                    local v118 = if vector.Magnitude > 0.001 then vector.Unit else Vector3.new(0, 0, 1)

                                    directName = "direct"

                                    if not fieldOfView then
                                        FieldOfView = CurrentCamera.FieldOfView
                                    end

                                    fieldOfView = 80

                                    local function v119()
                                        return v117, v117 - Vector3.new(0, 1, 0), v118
                                    end

                                    v40 = v119

                                    if waitOrAbort(1) then
                                        local maid3 = Maid.new()

                                        maid:GiveTask(maid3)

                                        for _, descendant in Lasers:GetDescendants() do
                                            if descendant:IsA("BasePart") then
                                                addLaserTrail(descendant, Pivot2.Position, v2 + 1.1 + 1.8, maid3)
                                                descendant.Transparency = 0
                                                maid3:GiveTask(function()
                                                    descendant.Transparency = 1
                                                end)
                                            elseif descendant:IsA("ParticleEmitter") then
                                                descendant.Enabled = true
                                                maid3:GiveTask(function()
                                                    descendant.Enabled = false
                                                end)
                                            end
                                        end

                                        for _, sound in sounds do
                                            sound:Play()
                                        end

                                        startDust("Cut")

                                        local v120 = os.clock()
                                        local Position2 = Pivot2.Position

                                        maid.laserSpin = RunService.RenderStepped:Connect(function()
                                            local v121 = math.clamp((os.clock() - v120) / v2, 0, 1)
                                            local v122 = v121 * 3.2114058236695664

                                            Lasers:PivotTo(CFrame.new(Position2) * CFrame.fromAxisAngle(Vector3.new(0, 1, 0), v122) * Pivot2.Rotation)

                                            if v121 >= 1 then
                                                maid.laserSpin = nil
                                            end
                                        end)

                                        if waitOrAbort(v2) then
                                            for _, value in sounds do
                                                value:Stop()
                                            end

                                            for _, v124 in t4.Cut or {} do
                                                v124.Enabled = false
                                            end

                                            startDust("Rumble")

                                            if v29 then
                                                v29:Play()
                                                Audio.FadeTo(v29, 1, 0.55)
                                            end

                                            local v123 = getShaker():StartShake(
                                                0.5,
                                                8,
                                                0.55,
                                                Vector3.new(0.15, 0.15, 0.15),
                                                Vector3.new(1, 1, 1)
                                            )

                                            if waitOrAbort(1.1) then
                                                local v125 = os.clock()
                                                local Drop = GETAWAY_CUTSCENE_ACTION.Drop
                                                local getawayCutsceneRemote = ReplicatedStorage.DealershipRobbery:FindFirstChild(DealershipRobberyConsts.GETAWAY_CUTSCENE_REMOTE_NAME)

                                                if getawayCutsceneRemote then
                                                    getawayCutsceneRemote:FireServer(Drop)
                                                end

                                                while n1 < v125 and os.clock() - v125 < 1 do
                                                    task.wait()
                                                end

                                                if not isAborted() then
                                                    local Explosion = CamShaker.Presets.Explosion

                                                    getShaker():Shake(Explosion)

                                                    local v126 = getShaker():StartShake(
                                                        1.4,
                                                        14,
                                                        1.08,
                                                        Vector3.new(0.2, 0.3, 0.2),
                                                        Vector3.new(1.5, 1, 1.5)
                                                    )

                                                    if v30 then
                                                        v30:Play()
                                                    end

                                                    for _, v135 in t4.Rumble or {} do
                                                        v135.Enabled = false
                                                    end

                                                    startDust("Fall")

                                                    for _, v136 in if t3.Dust then t3.Dust:GetDescendants() else {} do
                                                        if v136:IsA("ParticleEmitter") then
                                                            v136:Emit(5)
                                                        end
                                                    end

                                                    local _CFrame = t3.FallenBase.CFrame
                                                    local upAxisIndex = getUpAxisIndex(Pivot)
                                                    local v127 = ({ Pivot.XVector, Pivot.YVector, Pivot.ZVector })[upAxisIndex]
                                                    local v128 = if v127.Y < 0 then -v127 else v127
                                                    local v129 = ({ _CFrame.XVector, _CFrame.YVector, _CFrame.ZVector })[upAxisIndex]
                                                    local v130 = if v129.Y < 0 then -v129 else v129
                                                    local cframe3 = CFrame.fromRotationBetweenVectors(v128, v130)
                                                    local v131 = CFrame.new(_CFrame.Position) * cframe3 * Pivot.Rotation
                                                    local v132 = Pivot:Inverse() * v73:GetPivot()
                                                    local cframe = v131 * v132
                                                    local PrimaryPart = v73.PrimaryPart

                                                    local function getFloorAt(p24: number)
                                                        local v137 = Pivot.Position:Lerp(v131.Position, p24 * p24)
                                                        local Rotation = Pivot.Rotation
                                                        local Rotation2 = v131.Rotation
                                                        local v138 = math.clamp(p24, 0, 1)
                                                        local v139 = Rotation:Lerp(Rotation2, v138 * v138 * (3 - v138 * 2))

                                                        return CFrame.new(v137) * v139
                                                    end

                                                    local v133 = os.clock()
                                                    local v134 = false

                                                    maid.drop = RunService.PreSimulation:Connect(function()
                                                        local v140 = math.clamp((os.clock() - v133) / 1.8, 0, 1)
                                                        local v141 = Pivot.Position:Lerp(v131.Position, v140 * v140)
                                                        local Rotation = Pivot.Rotation
                                                        local Rotation2 = v131.Rotation
                                                        local v142 = math.clamp(v140, 0, 1)
                                                        local v143 = Rotation:Lerp(Rotation2, v142 * v142 * (3 - v142 * 2))
                                                        local cframe_2 = CFrame.new(v141) * v143

                                                        Floor:PivotTo(cframe_2)
                                                        v73:PivotTo(cframe_2 * v132)

                                                        if PrimaryPart then
                                                            PrimaryPart.AssemblyLinearVelocity = if v140 < 1 then (v131.Position - Pivot.Position) * (v140 * 2 / 1.8) else cframe.LookVector * 3
                                                            PrimaryPart.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                                                        end

                                                        if v140 >= 1 then
                                                            v134 = true
                                                            maid.drop = nil
                                                        end
                                                    end)

                                                    if waitOrAbort(0.63) then
                                                        maid3:DoCleaning()

                                                        if fieldOfView then
                                                            CurrentCamera.FieldOfView = FieldOfView
                                                        end

                                                        fieldOfView = nil

                                                        if Ceiling then
                                                            dealershipCutsceneHider:showTree(Ceiling)
                                                        end

                                                        local v144 = cframe.Y - (Pivot3.Y - v75)
                                                        local Position3 = cframe.Position
                                                        local LookVector2 = cframe.LookVector
                                                        local vector = Vector3.new(LookVector2.X, 0, LookVector2.Z)
                                                        local v145 = if vector.Magnitude > 0.001 then vector.Unit else Vector3.new(0, 0, 1)
                                                        local v146 = (CFrame.lookAt(Position3, Position3 + v145) * CFrame.Angles(0, 0.6981317007977318, 0)).LookVector * (v81 + 12)
                                                        local vector2 = Vector3.new(
                                                            cframe.X + v146.X,
                                                            v144 + 1.5,
                                                            cframe.Z + v146.Z
                                                        )
                                                        local y = goal.Y - Pivot3.Y
                                                        local unoccludedCameraPos = getUnoccludedCameraPos(
                                                            Vector3.new(cframe.X, vector2.Y, cframe.Z),
                                                            vector2,
                                                            filterDescendantsInstances
                                                        )
                                                        local v147 = cframe.Position + Vector3.new(0, y, 0)

                                                        local function v148()
                                                            return unoccludedCameraPos, v147 + Vector3.new(
                                                                0,
                                                                math.max(v73:GetPivot().Y - cframe.Y, 0) * 0.35,
                                                                0
                                                            ), nil
                                                        end

                                                        v40 = v148

                                                        while not (v134 or isAborted()) do
                                                            task.wait()
                                                        end

                                                        if not isAborted() then
                                                            v126:StartFadeOut(0.15)
                                                            getShaker():ShakeOnce(
                                                                7,
                                                                14,
                                                                0,
                                                                1.4,
                                                                Vector3.new(0.35, 0.5, 0.35),
                                                                Vector3.new(3, 1, 2)
                                                            )

                                                            if v31 then
                                                                v31:Play()
                                                            end

                                                            for _, v149 in t4.Fall or {} do
                                                                v149.Enabled = false
                                                            end

                                                            startDust("Land")
                                                            v123:StartFadeOut(0.75)

                                                            if v29 then
                                                                Audio.FadeTo(v29, 0, 1.5, function()
                                                                    v29:Stop()
                                                                end)
                                                            end

                                                            if waitOrAbort(0.3) then
                                                                local vector = Vector3.new(0, 8.5, v77 + 10)
                                                                local Z = vector.Z
                                                                local point2 = CFramePosition

                                                                local function getCarFlatFrame()
                                                                    local Pivot = v73:GetPivot()

                                                                    return getFlatFrame(Pivot, Pivot.Position)
                                                                end

                                                                local Pivot4 = v73:GetPivot()
                                                                local Pivot_4Position = Pivot4.Position
                                                                local LookVector2 = Pivot4.LookVector
                                                                local vector2 = Vector3.new(LookVector2.X, 0, LookVector2.Z)
                                                                local v150 = if vector2.Magnitude > 0.001 then vector2.Unit else Vector3.new(0, 0, 1)
                                                                local localPoint2 = CFrame.lookAt(Pivot_4Position, Pivot_4Position + v150):PointToObjectSpace(v32)

                                                                local function getPolar(p25: vector)
                                                                    local angle = math.atan2(-p25.X, -p25.Z)

                                                                    if angle < -1.5707963267948966 then
                                                                        angle += 6.283185307179586
                                                                    end

                                                                    return angle, Vector2.new(p25.X, p25.Z).Magnitude, p25.Y
                                                                end

                                                                local v151 = os.clock()

                                                                local function v152()
                                                                    local Pivot = v73:GetPivot()
                                                                    local PivotPosition = Pivot.Position
                                                                    local LookVector = Pivot.LookVector
                                                                    local vector3 = Vector3.new(LookVector.X, 0, LookVector.Z)
                                                                    local v153 = if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.new(0, 0, 1)
                                                                    local cframe = CFrame.lookAt(PivotPosition, PivotPosition + v153)
                                                                    local v154 = (os.clock() - v151) / 2.2
                                                                    local v155 = math.clamp(v154, 0, 1)
                                                                    local alpha = v155 * v155 * (3 - v155 * 2)
                                                                    local localPoint = cframe:PointToObjectSpace(point2)
                                                                    local angle = math.atan2(-localPoint.X, -localPoint.Z)

                                                                    if angle < -1.5707963267948966 then
                                                                        angle += 6.283185307179586
                                                                    end

                                                                    local v156 = angle
                                                                    local Magnitude = Vector2.new(localPoint.X, localPoint.Z).Magnitude
                                                                    local Y = localPoint.Y
                                                                    local v157 = v156 + (3.141592653589793 - v156) * alpha
                                                                    local v158 = Magnitude + (Z - Magnitude) * alpha
                                                                    local y = Y + (vector.Y - Y) * alpha
                                                                    local point = Vector3.new(
                                                                        -math.sin(v157) * v158,
                                                                        y,
                                                                        -math.cos(v157) * v158
                                                                    )
                                                                    local worldPoint = cframe:PointToWorldSpace(localPoint2:Lerp(Vector3.new(0, 2, -10), alpha))
                                                                    local worldPoint2 = cframe:PointToWorldSpace((Vector3.new(0, y, 0)))

                                                                    return getUnoccludedCameraPos(
                                                                        worldPoint2,
                                                                        cframe:PointToWorldSpace(point),
                                                                        filterDescendantsInstances
                                                                    ), worldPoint, nil
                                                                end

                                                                v40 = v152

                                                                if waitOrAbort(2.21) then
                                                                    for _, v160 in t4.Land or {} do
                                                                        v160.Enabled = false
                                                                    end

                                                                    local Position3 = cframe.Position
                                                                    local LookVector2 = cframe.LookVector
                                                                    local vector2 = Vector3.new(LookVector2.X, 0, LookVector2.Z)
                                                                    local v159 = Position3 + (if vector2.Magnitude > 0.001 then vector2.Unit else Vector3.new(0, 0, 1)) * 500

                                                                    AlexChassis.DriveToPosition(v115, v159, {
                                                                        arrivalRadius = 1,
                                                                        maxSpeed = 100
                                                                    })

                                                                    local function stopDriving()
                                                                        AlexChassis.StopDriveToPosition(v115)
                                                                        v115.LockMovement = false
                                                                    end

                                                                    maid:GiveTask(stopDriving)
                                                                    maid.barsOut = task.delay(1, easeBarsTo, 0)

                                                                    if waitOrAbort(1.5) then
                                                                        AlexChassis.StopDriveToPosition(v115)
                                                                        v115.LockMovement = false
                                                                        Controls:Enable()
                                                                        DealershipRobberyUtils.cleanUpSafely(maid2)

                                                                        local Done = GETAWAY_CUTSCENE_ACTION.Done
                                                                        local getawayCutsceneRemote = ReplicatedStorage.DealershipRobbery:FindFirstChild(DealershipRobberyConsts.GETAWAY_CUTSCENE_REMOTE_NAME)

                                                                        if getawayCutsceneRemote then
                                                                            getawayCutsceneRemote:FireServer(Done)
                                                                        end

                                                                        v27 = true
                                                                        CurrentCamera.CameraType = Enum.CameraType.Custom
                                                                        n7 = os.clock()
                                                                        directName = "blend"
                                                                        waitOrAbort(0.7)
                                                                    end
                                                                end
                                                            end
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end

                run()
            end

            local v28, v161 = DealershipRobberyUtils.runWithTimeout(play, v1)

            if not v28 then
                warn("[DealershipGetaway] cutscene error: " .. tostring(v161))
            end

            DealershipRobberyUtils.cleanUpSafely(maid, maid2)
            v3 = false

            if not v27 then
                local Abort = GETAWAY_CUTSCENE_ACTION.Abort
                local getawayCutsceneRemote = ReplicatedStorage.DealershipRobbery:FindFirstChild(DealershipRobberyConsts.GETAWAY_CUTSCENE_REMOTE_NAME)

                if getawayCutsceneRemote then
                    getawayCutsceneRemote:FireServer(Abort)
                end
            end
        else
            warn("[DealershipGetaway] cutscene: missing StartCutscene parts")

            local Abort = GETAWAY_CUTSCENE_ACTION.Abort
            local getawayCutsceneRemote2 = ReplicatedStorage.DealershipRobbery:FindFirstChild(DealershipRobberyConsts.GETAWAY_CUTSCENE_REMOTE_NAME)

            if getawayCutsceneRemote2 then
                getawayCutsceneRemote2:FireServer(Abort)
            end
        end
    else
        warn("[DealershipGetaway] cutscene: missing the character or StartCutscene parts")

        local Abort = GETAWAY_CUTSCENE_ACTION.Abort
        local getawayCutsceneRemote3 = ReplicatedStorage.DealershipRobbery:FindFirstChild(DealershipRobberyConsts.GETAWAY_CUTSCENE_REMOTE_NAME)

        if getawayCutsceneRemote3 then
            getawayCutsceneRemote3:FireServer(Abort)
        end
    end
end

local DealershipGetawayCutscene = {}

function DealershipGetawayCutscene.isActive()
    return v3
end

function DealershipGetawayCutscene.init()
    ReplicatedStorage.DealershipRobbery:WaitForChild(DealershipRobberyConsts.GETAWAY_CUTSCENE_REMOTE_NAME).OnClientEvent:Connect(function(p26)
        if p26 == GETAWAY_CUTSCENE_ACTION.Play then
            task.spawn(playCutscene)
        elseif p26 == GETAWAY_CUTSCENE_ACTION.DropAllowed then
            n1 = os.clock()
        end
    end)
end

return DealershipGetawayCutscene
