local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
require(ReplicatedStorage.App.RunConsts)
require(ReplicatedStorage.App.RunUtils)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local lastTime = 0

UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.Gamepad1 then
        lastTime = os.clock()
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.Gamepad1 then
        lastTime = os.clock()
    end
end)

local function canAimAssist()
    if Players.LocalPlayer:GetAttribute("AimbotEnabled") or InputUtils.isGamepad() and os.clock() - lastTime > 10 then
        return true
    end

    return false
end

local function hasLineOfSight(ancestor, p1: vector)
    local CFramePosition = workspace.CurrentCamera.CFrame.Position
    local direction = p1 - CFramePosition
    local raycastParams = RaycastParams.new()

    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.RespectCanCollide = true
    raycastParams.FilterDescendantsInstances = { Players.LocalPlayer.Character, workspace.Items }
    raycastParams.IgnoreWater = true

    local raycastResult = workspace:Raycast(CFramePosition, direction, raycastParams)

    if not raycastResult then
        return true
    end

    return raycastResult.Instance:IsDescendantOf(ancestor)
end

return {
    aimAssist = function(p2, callback)
        local maid = Maid.new()
        local CurrentCamera = workspace.CurrentCamera
        local AimbotEnabled = Players.LocalPlayer:GetAttribute("AimbotEnabled") == true
        local Pivot = Players.LocalPlayer.Character:GetPivot()
        local PivotPosition = Pivot.Position
        local LookVector = Pivot.LookVector

        local function findBestCharacter()
            local t1 = {}
            local seen = {}

            local function handleCharacter(parent)
                if seen[parent] then
                    return
                end

                seen[parent] = true

                local Humanoid = parent:FindFirstChild("Humanoid")

                if not Humanoid or Humanoid.Health == 0 or parent == Players.LocalPlayer.Character then
                    return
                end

                local Player = Players:GetPlayerFromCharacter(parent)

                if not ReplicatedStorage:GetAttribute("FriendlyFire")
                    and Player
                    and PlayerUtils.getTeam(Player) == PlayerUtils.getTeam(Players.LocalPlayer) then
                    return
                end

                local PrimaryPart = parent.PrimaryPart

                if not PrimaryPart then
                    return
                end

                local Head = parent:FindFirstChild("Head")
                local offset = Vector3.new(0, 0, 0)

                if Head then
                    offset = (Head.Position - PrimaryPart.Position) * Vector3.new(0, 1, 0) / 2
                end

                local v1 = PrimaryPart.CFrame * offset

                if hasLineOfSight(parent, v1) then
                    table.insert(t1, {
                        humanoid = Humanoid,
                        part = PrimaryPart,
                        offset = offset,
                        distance = (v1 - PivotPosition).Magnitude,
                        dot = (v1 - PivotPosition).Unit:Dot(LookVector)
                    })
                end
            end

            for _, humanoid in CollectionService:GetTagged("Humanoid") do
                handleCharacter(humanoid.Parent)
            end

            table.sort(t1, function(a, b)
                return a.dot > b.dot
            end)

            for i = 1, #t1 do
                local v2 = t1[i]

                if v2.dot > 0.9396926207859084 and v2.distance <= 100 then
                    return v2
                end
            end

            return nil
        end

        local bestCharacter = findBestCharacter()

        if not bestCharacter then
            return nil
        end

        local part = bestCharacter.part

        maid:GiveTask(RunService.RenderStepped:Connect(function(dt)
            local goal = CFrame.lookAt(CurrentCamera.CFrame.Position, part.CFrame * bestCharacter.offset)
            local MouseLocation = p2:GetMouseLocation()
            local ray = CurrentCamera:ViewportPointToRay(MouseLocation.X, MouseLocation.Y, 0)
            local cross = ray.Direction:Cross(CurrentCamera.CFrame.LookVector)
            local dot = ray.Direction:Dot(CurrentCamera.CFrame.LookVector)

            if dot < 0.999 then
                local angle = math.acos(dot)

                goal *= CFrame.fromAxisAngle(cross, angle)
            end

            local v3 = part.CFrame * bestCharacter.offset

            if not hasLineOfSight(part.Parent, v3)
                or (Players.LocalPlayer.Character:GetPivot().Position - v3).Magnitude > 100 then
                callback()
            else
                local alpha = 1 - math.exp(-9 * dt)

                if AimbotEnabled then
                    alpha = 1
                end

                CurrentCamera.CFrame = CurrentCamera.CFrame:Lerp(goal, alpha)

                if not (Players.LocalPlayer:GetAttribute("AimbotEnabled") or InputUtils.isGamepad()
                    and os.clock() - lastTime > 10)
                    or bestCharacter.humanoid.Health == 0 then
                    callback()
                elseif not part:IsDescendantOf(workspace) then
                    callback()
                end
            end
        end))

        return maid
    end,
    canAimAssist = canAimAssist
}
