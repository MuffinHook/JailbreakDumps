local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local BriefcaseUtils = require(ReplicatedStorage.AirDrop.BriefcaseUtils)
local MinimapService = require(ReplicatedStorage.App.MinimapService)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local EzUtils = require(ReplicatedStorage.EzUi.EzUtils)
local Binder = require(ReplicatedStorage.Std.Binder)
local Maid = require(ReplicatedStorage.Std.Maid)
local UI = require(ReplicatedStorage.Module.UI)
local Roact = require(ReplicatedStorage.Roact)
local Audio = require(ReplicatedStorage.Std.Audio)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
require(ReplicatedStorage.Std.ColorUtils)
local Interval = require(ReplicatedStorage.Std.Interval)
local LevelUISystem = require(ReplicatedStorage.Game.Level2.LevelUISystem)
local SpectateConsts = require(ReplicatedStorage.Spectate.SpectateConsts)
local CircleAction = UI.CircleAction
local goal = Color3.fromRGB(4, 141, 39)
local start = Color3.fromRGB(255, 255, 255)
local v1 = if RunUtils.isStudio() then 20 else 600
local TankRoyale = {}

function TankRoyale.launch(maid, instance)
    local RoyaleBriefcase = Binder.new("RoyaleBriefcase", function(validRoot)
        local maid = Maid.new()
        local t1 = {
            Name = "Open Briefcase",
            Timed = true,
            Duration = 0.5,
            Dist = 16,
            Callback = function(_, p3)
                if p3 then
                    validRoot:FindFirstChild("ClaimRemote"):FireServer()
                end

                return true
            end,
            Part = validRoot.PrimaryPart,
            ValidRoot = validRoot
        }

        maid:GiveTask(CircleAction.Add(t1, validRoot))

        local function updatePosition()
            local BriefcaseOrigin = validRoot:GetAttribute("BriefcaseOrigin")
            local BriefcaseTarget = validRoot:GetAttribute("BriefcaseTarget")
            local BriefcaseLandNormal = validRoot:GetAttribute("BriefcaseLandNormal")
            local BriefcaseDuration = validRoot:GetAttribute("BriefcaseDuration")
            local BriefcaseBornAt = validRoot:GetAttribute("BriefcaseBornAt")
            local elapsed = workspace:GetServerTimeNow() - BriefcaseBornAt

            if BriefcaseDuration <= elapsed then
                elapsed = BriefcaseDuration
                maid.updatePosition = nil
            end

            validRoot:PivotTo(BriefcaseUtils.getCFrameAt(
                elapsed,
                BriefcaseOrigin,
                BriefcaseTarget,
                BriefcaseLandNormal,
                BriefcaseDuration
            ))
        end

        updatePosition()
        maid.updatePosition = RunService.Heartbeat:Connect(updatePosition)

        return maid
    end)

    maid:GiveTask(RoyaleBriefcase)
    RoyaleBriefcase:Start()

    local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect")

    ColorCorrectionEffect.Name = "RoyaleColorCorrection"
    ColorCorrectionEffect.Enabled = true
    ColorCorrectionEffect.TintColor = Color3.new(1, 1, 1)
    ColorCorrectionEffect.Parent = game:GetService("Lighting")
    maid:GiveTask(ColorCorrectionEffect)

    local worldPositionBinding, updateWorldPositionBinding = Roact.createBinding(Vector3.new(0, 0, 0))
    local worldRadiusBinding, updateWorldRadiusBinding = Roact.createBinding(0)
    local v2, v5 = Roact.createBinding(Vector3.new(0, 0, 0))
    local v3, v6 = Roact.createBinding(0)
    local characterInStorm = false
    local startTime = os.clock()

    local function processCharacterInStorm(characterInStorm2)
        if os.clock() - startTime < 5 or characterInStorm == characterInStorm2 then
            return
        end

        characterInStorm = characterInStorm2
        Audio.ObjectLocal(Players.LocalPlayer, 3217484827)

        local startTime2 = os.clock()

        maid.animateStormColor = RunService.Heartbeat:Connect(function()
            local alpha = (os.clock() - startTime2) / 2

            if alpha >= 1 then
                maid.animateStormColor = nil
            end

            if not characterInStorm2 then
                alpha = 1 - alpha
            end

            ColorCorrectionEffect.TintColor = start:Lerp(goal, alpha)
        end)
    end

    local clone = ReplicatedStorage.GameMode.Res:FindFirstChild("StormRing"):Clone()

    clone.Transparency = 0
    clone.Color = Color3.fromRGB(4, 141, 39)
    clone:FindFirstChild("Mesh").VertexColor = Vector3.new(goal.R, goal.G, goal.B)
    clone.Parent = workspace
    maid:GiveTask(clone)
    maid:GiveTask(RunService.Heartbeat:Connect(function()
        local value = worldPositionBinding:getValue()
        local StormWorldPosition = instance:GetAttribute("StormWorldPosition")

        if StormWorldPosition then
            value = value:Lerp(StormWorldPosition, 0.1)
            updateWorldPositionBinding(value)
        end

        local value2 = worldRadiusBinding:getValue()
        local StormWorldRadius = instance:GetAttribute("StormWorldRadius")

        if StormWorldRadius then
            value2 += (StormWorldRadius - value2) * 0.1
            updateWorldRadiusBinding(value2)
        end

        clone:FindFirstChild("Mesh").Scale = Vector3.new(
            2 * value2 * 0.023809523809523808,
            30,
            2 * value2 * 0.023809523809523808
        )
        clone.CFrame = CFrame.new(value.X, 500, value.Z)

        local rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)

        if rootPart then
            local v7 = (rootPart.Position - value) * Vector3.new(1, 0, 1)
            local BattleRoyaleAlive = rootPart.Parent:GetAttribute("BattleRoyaleAlive") == true

            processCharacterInStorm(value2 < v7.Magnitude and BattleRoyaleAlive)
        end
    end))

    local function updatePositionTarget()
        v5(instance:GetAttribute("StormWorldPositionTarget") or Vector3.new(0, 0, 0))
    end

    instance:GetAttributeChangedSignal("StormWorldPositionTarget"):Connect(updatePositionTarget)
    v5(instance:GetAttribute("StormWorldPositionTarget") or Vector3.new(0, 0, 0))

    local function updateRadiusTarget()
        v6(instance:GetAttribute("StormWorldRadiusTarget") or 0)
    end

    instance:GetAttributeChangedSignal("StormWorldRadiusTarget"):Connect(updateRadiusTarget)
    v6(instance:GetAttribute("StormWorldRadiusTarget") or 0)
    maid:GiveTask(MinimapService.addCircle({
        name = "battleRoyale",
        transparency = 0.8,
        worldPositionBinding = worldPositionBinding,
        worldRadiusBinding = worldRadiusBinding,
        color = goal
    }))
    maid:GiveTask(MinimapService.addCircle({
        name = "battleRoyaleTarget",
        transparency = 0.5,
        worldPositionBinding = v2,
        worldRadiusBinding = v3,
        color = goal
    }))
    LevelUISystem.hideTopbar()
    maid:GiveTask(LevelUISystem.showTopbar)

    local clone2 = ReplicatedStorage.GameMode.Res:FindFirstChild("BRGui"):Clone()

    maid:GiveTask(clone2)
    clone2.Parent = Players.LocalPlayer.PlayerGui

    if EzUtils.isSmallScreen() then
        clone2.Stats.Position = UDim2.new(0.75, 0, 0.01, 15)
    end

    clone2.Enabled = true
    clone2.Stats.Players.ImageColor3 = Color3.fromRGB(78, 189, 72)
    clone2.Stats.Time.ImageColor3 = Color3.fromRGB(78, 189, 72)
    clone2.Stats.Players.TextLabel.TextColor3 = Color3.fromRGB(0, 255, 51)
    clone2.Stats.Time.TextLabel.TextColor3 = Color3.fromRGB(0, 255, 51)
    clone2.Stats.Visible = true

    local function updatePlayersAlive()
        clone2.Stats.Players.TextLabel.Text = tostring(#CollectionService:GetTagged(SpectateConsts.SPECTATE_TAG_NAME))
    end

    clone2.Stats.Players.TextLabel.Text = tostring(#CollectionService:GetTagged(SpectateConsts.SPECTATE_TAG_NAME))
    maid:GiveTask(CollectionService:GetInstanceAddedSignal(SpectateConsts.SPECTATE_TAG_NAME):Connect(updatePlayersAlive))
    maid:GiveTask(CollectionService:GetInstanceRemovedSignal(SpectateConsts.SPECTATE_TAG_NAME):Connect(updatePlayersAlive))

    local v4 = v1
    local GameModeBornAt = instance:GetAttribute("GameModeBornAt")

    maid:GiveTask(Interval.every(1):Connect(function()
        local v8 = v4 - (workspace:GetServerTimeNow() - GameModeBornAt)

        if v8 < 0 then
            v8 = 0
        end

        local v9 = math.floor(v8 / 60)
        local v10 = math.floor(v8 % 60)

        clone2.Stats.Time.TextLabel.Text = ("%02d:%02d"):format(v9, v10)
    end))
end

return TankRoyale
