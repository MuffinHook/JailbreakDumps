local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Promise = require(ReplicatedStorage.Std.Promise)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local Players = game:GetService("Players")
local CurrentCamera = workspace.CurrentCamera
local Audio = require(ReplicatedStorage.Std.Audio)
require(ReplicatedStorage.Module.Confirmation)
local Dialogue = require(ReplicatedStorage.Module.Dialogue)
local Maid = require(ReplicatedStorage.Std.Maid)
local DoorBinder = require(ReplicatedStorage.Door2.DoorBinder)
local DoorUtils = require(ReplicatedStorage.Door2.DoorUtils)
local Interval = require(ReplicatedStorage.Std.Interval)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
require(ReplicatedStorage.Std.Binder)
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local MansionRobberyUtils = require(ReplicatedStorage.MansionRobbery.MansionRobberyUtils)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local RobberyUtils = require(ReplicatedStorage.Robbery.RobberyUtils)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local MansionRobberyConsts = require(ReplicatedStorage.MansionRobbery.MansionRobberyConsts)
local PlayersEnteredIntroCutscene = require(ReplicatedStorage.MansionRobbery.Res.PlayersEnteredIntroCutscene)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local MansionRobberyApp = require(ReplicatedStorage.MansionRobbery.UI.MansionRobberyApp)
local mansionRobberyStore = require(ReplicatedStorage.MansionRobbery.mansionRobberyStore)
local MansionRobberyBinder = {}

MansionRobberyBinder.__index = MansionRobberyBinder
setmetatable(MansionRobberyBinder, BaseObject)

function MansionRobberyBinder.new(p1, p2)
    local self = BaseObject.new(p1)

    setmetatable(self, MansionRobberyBinder)

    local function handleProgressionState()
        local maid = Maid.new()

        self.maid.progressionMaid = maid

        if not MansionRobberyUtils.getIsPlayerInRobbery(self.obj, Players.LocalPlayer) then
            return
        end

        local progressionState = MansionRobberyUtils.getProgressionState(self.obj)

        if progressionState == MansionRobberyConsts.PROGRESSION_STATE.WaitForEnter then
            self:_launchWaitForEnter(maid)
        elseif progressionState == MansionRobberyConsts.PROGRESSION_STATE.PlayersEnteredIntroCutscene then
            self:_launchIntroCutscene(maid)
            self:_launchMusic2(maid)
        elseif progressionState == MansionRobberyConsts.PROGRESSION_STATE.RunAwayEndCutscene then
            self:_launchRunAwayEndCutscene(maid)
            self.maid.currRobberyMaid.music2 = nil
        end
    end

    handleProgressionState()
    self.maid:GiveTask(MansionRobberyUtils.getProgressionStateChangedSignal(self.obj):Connect(handleProgressionState))

    local function handleStatus()
        local status = RobberyUtils.getStatus(self.obj)
        local maid = Maid.new()

        self.maid.currRobberyMaid = maid

        if MansionRobberyUtils.getIsPlayerInRobbery(self.obj, Players.LocalPlayer)
            and status == RobberyConsts.ENUM_STATUS.STARTED then
            self:_hookBossCameras(maid)
            self:_launchStarted(maid)
        end
    end

    handleStatus()
    self.maid:GiveTask(RobberyUtils.getStatusChangedSignal(self.obj):Connect(handleStatus))
    self.pctClosed, self.updatePctClosed = Roact.createBinding(0)
    self.maid.localPlayerRobberyMaid = Maid.new()

    local function handleLocalPlayerInRobbery()
        handleProgressionState()
        handleStatus()
        self.maid.localPlayerRobberyMaid:DoCleaning()

        if MansionRobberyUtils.getIsPlayerInRobbery(self.obj, Players.LocalPlayer) then
            local MansionRobberyUI = Roact.mount(
                createElement("ScreenGui", {
                    ResetOnSpawn = false,
                    IgnoreGuiInset = true,
                    DisplayOrder = 3,
                    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
                    ScreenInsets = Enum.ScreenInsets.None
                }, {
                    Roact.createElement(RoactRodux.StoreProvider, {
                        store = mansionRobberyStore
                    }, {
                        createElement(MansionRobberyApp, {
                            charPerSecond = MansionRobberyConsts.CHAR_PER_SECOND,
                            pctClosed = self.pctClosed
                        })
                    })
                }),
                Players.LocalPlayer.PlayerGui,
                "MansionRobberyUI"
            )

            self.maid.localPlayerRobberyMaid:GiveTask(function()
                Roact.unmount(MansionRobberyUI)
            end)
        end
    end

    self.maid:GiveTask(RxInstanceUtils.observeOneChildNamed(self.obj, MansionRobberyConsts.IN_ROBBERY_FOLDER_NAME, function(p3, maid)
        maid:GiveTask(RxInstanceUtils.observeChildren(p3, function(p4, maid)
            if p4.Name == tostring(Players.LocalPlayer.UserId) then
                handleLocalPlayerInRobbery()
                maid:GiveTask(p4.Changed:Connect(handleLocalPlayerInRobbery))
            end
        end))
    end))
    self.mapCurveData = {
        introCutscene1 = {
            curve = PlayersEnteredIntroCutscene
        }
    }

    local attemptExitElevatorRemote = p2.attemptExitElevatorRemote

    local function shouldExitConfirmationBeOpen()
        return MansionRobberyUtils.isPlayerInElevator(self.obj, Players.LocalPlayer)
            and not MansionRobberyUtils.getIsElevatorMoving(self.obj)
            and RobberyUtils.getStatus(self.obj) == RobberyConsts.ENUM_STATUS.OPENED
    end

    self.maid:GiveTask(RxInstanceUtils.observeOneChildNamed(self.obj, MansionRobberyConsts.EXIT_ELEVATOR_PART_NAME, function(part, maid)
        local t2 = {
            Name = "Exit Elevator",
            Dist = 25,
            Part = part,
            Callback = function()
                attemptExitElevatorRemote:FireServer()
            end
        }

        maid:GiveTask(CircleAction.Add(t2, t2))
    end))
    self.maid:GiveTask(RxInstanceUtils.observeAttribute(Players.LocalPlayer, "MansionInvites", function(p5)
        if self.obj:FindFirstChild("InviteCount") then
            self.obj.InviteCount.SurfaceGui.TextLabel.Text = tostring(p5)
        end
    end))

    return self
end

function MansionRobberyBinder._launchStarted(_, maid)
    maid:GiveTask(Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 11794013749, {
        Looped = true,
        Volume = 1
    }))

    local sound = Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 11793724573, {
        Looped = true,
        Volume = 0.5,
        Group = game:GetService("SoundService").RobberyMusic
    })

    maid.music1 = function()
        Audio.promiseFadeTo(sound, 0, 3):andThen(function()
            sound:Destroy()
        end)
    end
end

function MansionRobberyBinder._launchMusic2(self)
    local currRobberyMaid = self.maid.currRobberyMaid

    currRobberyMaid.music1 = nil

    local sound = Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 11793723268, {
        Looped = true,
        Volume = 0.5,
        Group = game:GetService("SoundService").RobberyMusic
    })

    function currRobberyMaid.music2()
        Audio.promiseFadeTo(sound, 0, 3):andThen(function()
            sound:Destroy()
        end)
    end
end

local t1 = {
    doorModel = "Door",
    conePart = "Cone",
    floorCircle = "FloorCircle"
}

function MansionRobberyBinder._hookBossCameras(self)
    local currRobberyMaid = self.maid.currRobberyMaid
    local BossRoomCamera = ManifestBinder.new("BossRoomCamera", t1, function(_, p10)
        local maid = Maid.new()

        p10.conePart.Transparency = 0.95
        maid:GiveTask(function()
            p10.conePart.Transparency = 1
        end)
        p10.floorCircle.Transparency = 0.95
        maid:GiveTask(function()
            p10.floorCircle.Transparency = 1
        end)

        local BoolValue = Instance.new("BoolValue")

        BoolValue.Name = "IsInFloorCircle"
        BoolValue.Parent = nil
        maid:GiveTask(BoolValue)

        local doorModel = p10.doorModel

        maid:GivePromise(DoorBinder:Promise(doorModel):andThen(function(p11)
            local function updateCone()
                local innerModel = DoorUtils.getInnerModel(doorModel)
                local LookVector = innerModel.PrimaryPart.CFrame.LookVector
                local PrimaryPartPosition = innerModel.PrimaryPart.Position
                local v1 = GeomUtils.intersectRayPlane(
                    PrimaryPartPosition,
                    LookVector,
                    PrimaryPartPosition + Vector3.new(0, -40, 0),
                    Vector3.new(0, 1, 0)
                )

                if v1 then
                    local position = PrimaryPartPosition + LookVector * 3
                    local target = v1 + LookVector * 6
                    local distance = (target - position).Magnitude

                    p10.conePart.Size = Vector3.new(15, distance, 15)
                    p10.conePart.CFrame = CFrame.lookAt(position, target, Vector3.new(1, 1, 1).Unit) * CFrame.new(0, 0, -distance / 2) * CFrame.Angles(1.5707963267948966, 0, 0)
                    p10.floorCircle.CFrame = CFrame.new(v1)
                end
            end

            updateCone()
            maid:GiveTask(p11:SetUpdateCallback(updateCone))
        end))
        maid:GiveTask(Interval.every(0.25):Connect(function()
            local rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)
            local v2 = false

            if rootPart and (rootPart.Position - p10.floorCircle.Position).Magnitude <= p10.floorCircle.Size.X * 0.5 then
                v2 = true
                BoolValue.Parent = rootPart.Parent
            end

            if not v2 then
                BoolValue.Parent = nil
            end
        end))

        return maid
    end)

    BossRoomCamera:Start()
    currRobberyMaid:GiveTask(BossRoomCamera)
end

function MansionRobberyBinder.IsPlayerInRobbery(self, p13)
    return MansionRobberyUtils.getIsPlayerInRobbery(self.obj, p13)
end

function MansionRobberyBinder._getCameraRelativePart(self)
    return self.obj:FindFirstChild("CameraRelative")
end

function MansionRobberyBinder._getAuthoringCameraRelativeCFrame(self)
    local cameraRelativePart = self:_getCameraRelativePart()
    local v3 = cameraRelativePart
        and cameraRelativePart:GetAttribute(MansionRobberyConsts.CAMERA_RELATIVE_AUTHORING_ATTR_NAME)

    if typeof(v3) == "CFrame" then
        return v3
    end

    return MansionRobberyConsts.AUTHORING_CAMERA_RELATIVE_CF
end

function MansionRobberyBinder._studioCutsceneCFrameToWorld(self: table, p17: CFrame)
    local cameraRelativePart = self:_getCameraRelativePart()

    assert(cameraRelativePart, "Missing CameraRelative")

    return cameraRelativePart.CFrame * self:_getAuthoringCameraRelativeCFrame():Inverse() * p17
end

function MansionRobberyBinder._getCameraRelativeLocalCFrame(self: table, p19: CFrame)
    local cameraRelativePart = self:_getCameraRelativePart()

    assert(cameraRelativePart, "Missing CameraRelative")

    return cameraRelativePart.CFrame * p19
end

function MansionRobberyBinder._promisePlayCurve(p20: table, introCutscene1, p21: number, duration: number)
    local curve = introCutscene1.curve

    if not curve.PointData then
        curve:Generate()
    end

    local ProgressRaw, ProgressRaw2, ProgressRaw3
    local maid = Maid.new()

    return Promise.new(function(resolve, _, onCancel)
        local v4 = false
        local startTime = os.clock()

        if not onCancel(function()
            maid:DoCleaning()
        end) then
            maid:GiveTask(RunService.PreRender:Connect(function(dt)
                local alpha = (os.clock() - startTime) / (duration - 0.1)

                if alpha >= 1 then
                    if not v4 then
                        v4 = true
                        maid:GiveTask(task.delay(0.1, function()
                            task.defer(maid.DoCleaning, maid)
                            resolve()
                        end))
                    end

                    alpha = 1
                end

                local ProgressRaw4, ProgressRaw5, ProgressRaw6 = curve:GetProgressRaw(curve:GetCurveValueAt(alpha), p21, dt)

                if not ProgressRaw then
                    ProgressRaw = ProgressRaw4
                end

                if not ProgressRaw2 then
                    ProgressRaw2 = ProgressRaw5
                end

                if not ProgressRaw3 then
                    ProgressRaw3 = ProgressRaw6
                end

                ProgressRaw += (ProgressRaw4 - ProgressRaw) * 0.1
                ProgressRaw2 += (ProgressRaw5 - ProgressRaw2) * 0.1
                ProgressRaw3 += (ProgressRaw6 - ProgressRaw3) * 0.1

                local v5 = CFrame.lookAt(Vector3.new(0, 0, 0), ProgressRaw2, ProgressRaw3) + ProgressRaw

                CurrentCamera.CFrame = p20:_studioCutsceneCFrameToWorld(v5)
            end))
        end
    end)
end

function MansionRobberyBinder._launchWaitForEnter(p23, maid)
    maid:GiveTask(task.delay(3, function()
        local Players2 = Players:GetPlayers()
        local filtered = TableUtils.filter(Players2, function(p24)
            return MansionRobberyUtils.getIsPlayerInRobbery(p23.obj, p24)
        end)
        local text = ("%s: \"Okay %s.. let's find his office.\""):format(
            filtered[math.random(1, #filtered)].DisplayName,
            if #filtered > 1 then "team" else ""
        )

        mansionRobberyStore:dispatch({
            type = "setDialogueText",
            text = text
        })
        maid:GivePromise(Promise.delay(5 + utf8.len(text) / MansionRobberyConsts.CHAR_PER_SECOND):finally(function()
            mansionRobberyStore:dispatch({
                type = "setDialogueText",
                text = ""
            })
        end))
    end))
end

local cutsceneDialogue1Data = require(ReplicatedStorage.MansionRobbery.cutsceneDialogue1Data)
local n1 = 0

for _, value in cutsceneDialogue1Data do
    n1 += value.Duration
end

function MansionRobberyBinder._launchIntroCutscene(self, maid)
    CurrentCamera.CameraType = Enum.CameraType.Scriptable
    maid:GiveTask(function()
        CurrentCamera.CameraType = Enum.CameraType.Custom
    end)
    self.updatePctClosed(0.4)
    maid:GiveTask(function()
        self.updatePctClosed(0)
    end)
    maid:GiveTask(function()
        mansionRobberyStore:dispatch({
            type = "setDialogueText",
            text = ""
        })
    end)

    local dialogue = Dialogue.new()

    dialogue:LoadData(cutsceneDialogue1Data)
    dialogue:Connect("IntroCurve", function(p26)
        maid:GivePromise(self:_promisePlayCurve(self.mapCurveData.introCutscene1, 4, p26.Duration))
    end)

    local _CFrame

    maid:GiveTask(function()
        if dialogue.Destroy then
            dialogue:Destroy()
        end
    end)
    maid:GiveTask(dialogue.OnMessage:Connect(function(p27)
        if p27.IsPlayer then
            local Players2 = Players:GetPlayers()
            local filtered = TableUtils.filter(Players2, function(p28)
                return MansionRobberyUtils.getIsPlayerInRobbery(self.obj, p28)
            end)

            mansionRobberyStore:dispatch({
                type = "setDialogueText",
                text = ("%s: %s"):format(filtered[math.random(1, #filtered)].DisplayName, p27.Text)
            })
        else
            mansionRobberyStore:dispatch({
                type = "setDialogueText",
                text = p27.Text
            })
        end

        if p27.GRAB_CAMERA then
            _CFrame = CurrentCamera.CFrame
        end

        if p27.IsPlayer then
            CurrentCamera.CFrame = self:_getCameraRelativeLocalCFrame(CFrame.new(
                2.75805664,
                5.60137939,
                62.3071289,
                0.960502386,
                0.0158457458,
                -0.277820319,
                0,
                0.998377442,
                0.056943398,
                0.278271854,
                -0.0546942689,
                0.958943903
            ))
        elseif p27.IsBoss and _CFrame then
            CurrentCamera.CFrame = _CFrame
        end
    end))

    local function updateBornAt()
        if dialogue.SetBornAt == nil then
            return
        end

        local introCutsceneBornAt = self.obj:GetAttribute(MansionRobberyConsts.INTRO_CUTSCENE_BORN_AT_ATTR_NAME)

        if introCutsceneBornAt and not (n1 < workspace:GetServerTimeNow() - introCutsceneBornAt) then
            dialogue:SetBornAt(introCutsceneBornAt)
        end
    end

    if dialogue.SetBornAt ~= nil then
        local introCutsceneBornAt = self.obj:GetAttribute(MansionRobberyConsts.INTRO_CUTSCENE_BORN_AT_ATTR_NAME)

        if introCutsceneBornAt and not (n1 < workspace:GetServerTimeNow() - introCutsceneBornAt) then
            dialogue:SetBornAt(introCutsceneBornAt)
        end
    end

    dialogue.Maid:GiveTask(self.obj:GetAttributeChangedSignal(MansionRobberyConsts.INTRO_CUTSCENE_BORN_AT_ATTR_NAME):Connect(updateBornAt))
    dialogue:VerifyAllConnected()
    dialogue:Run()
end

function MansionRobberyBinder._launchRunAwayEndCutscene(self, maid)
    local t3 = {
        "VP: This is not the end for me!",
        "VP: I'll be back with a vengeance!",
        "VP: I may be beaten, but I am not defeated!",
        "VP: You won't take me today!",
        "VP: Where I'm going, you'll never touch me!"
    }
    local t4 = {
        "We did it...?",
        "That was intense, but we did it!",
        "I'm so glad that's over, but we can't rest. We will discover his whereabouts.",
        "Good riddance."
    }

    CurrentCamera.CameraType = Enum.CameraType.Scriptable
    maid:GiveTask(function()
        CurrentCamera.CameraType = Enum.CameraType.Custom
    end)
    self.updatePctClosed(0.4)
    maid:GiveTask(function()
        self.updatePctClosed(0)
    end)
    maid:GiveTask(function()
        mansionRobberyStore:dispatch({
            type = "setDialogueText",
            text = ""
        })
    end)
    CurrentCamera.CFrame = self:_getCameraRelativeLocalCFrame(CFrame.new(
        29.6342773,
        11.0867615,
        111.834961,
        -0.751779616,
        -0.105196744,
        0.650969386,
        7.45058149e-9,
        0.987192988,
        0.159530535,
        -0.65941453,
        0.11993181,
        -0.742151499
    ))

    local Players2 = Players:GetPlayers()
    local filtered = TableUtils.filter(Players2, function(p30)
        return MansionRobberyUtils.getIsPlayerInRobbery(self.obj, p30)
    end)
    local v6 = filtered[math.random(1, #filtered)]
    local text = ("%s: %s"):format(v6.DisplayName, t4[math.random(1, #t4)])
    local v7 = t3[math.random(1, #t3)]
    local v8 = ("%s: %s"):format(v6.DisplayName, "Let's follow him!")

    mansionRobberyStore:dispatch({
        type = "setDialogueText",
        text = text
    })
    maid:GivePromise(Promise.delay(2 + utf8.len(text) / MansionRobberyConsts.CHAR_PER_SECOND):andThen(function()
        mansionRobberyStore:dispatch({
            type = "setDialogueText",
            text = v7
        })

        return Promise.delay(2 + utf8.len(v7) / MansionRobberyConsts.CHAR_PER_SECOND)
    end):andThen(function()
        mansionRobberyStore:dispatch({
            type = "setDialogueText",
            text = v8
        })

        return Promise.delay(2 + utf8.len(v8) / MansionRobberyConsts.CHAR_PER_SECOND)
    end):andThen(function()
        task.defer(maid.DoCleaning, maid)
    end))
end

return ManifestBinder.new(MansionRobberyConsts.TAG_NAME, {
    attemptExitElevatorRemote = MansionRobberyConsts.ATTEMPT_EXIT_ELEVATOR_REMOTE_NAME
}, MansionRobberyBinder)
