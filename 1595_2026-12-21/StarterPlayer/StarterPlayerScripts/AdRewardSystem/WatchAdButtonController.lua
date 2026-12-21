local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Notification = require(ReplicatedStorage.Game.Notification)

local function AdDebugPrint(...)
end

local AdRewardsController = require(script.Parent:WaitForChild("AdRewardsController"))
local Telemetry = require(script.Parent.Telemetry)
local WatchAdButtonController = {}
local AdRewardEvents = ReplicatedStorage:WaitForChild("AdRewardSystem"):WaitForChild("AdRewardEvents")
local GrantReward = AdRewardEvents:WaitForChild("GrantReward")
local GetAdPlacementStatus = AdRewardEvents:WaitForChild("GetAdPlacementStatus")
local PlayerGui, PlayAd, GetAdState, GetCurrentRegionTag
local descendants = {}
local t1 = {}
local t2 = {}
local t3 = {}
local v1
local t4 = {}
local n1 = 0

local function registerTween(tween)
    if tween then
        table.insert(t4, tween)
    end

    return tween
end

local function CancelAllIdleTweens()
    n1 += 1

    for _, value in ipairs(t4) do
        if value then
            pcall(function()
                value:Cancel()
            end)
        end
    end

    table.clear(t4)
end

local function getAvailability()
    if not GetAdState then
        warn("WatchAdButtonController: GetAdState not set")

        return false, false, false
    end

    return GetAdState()
end

local function tweenGuiPosition(moveFrame, position: UDim2, moveTime: number?)
    if not moveFrame or not moveFrame.Parent then
        return nil
    end

    CancelAllIdleTweens()

    local tween = TweenService:Create(
        moveFrame,
        TweenInfo.new(moveTime or 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
        {
            Position = position
        }
    )

    if tween then
        table.insert(t4, tween)
    end

    tween:Play()

    return tween
end

local function bouncelooptween(p1, p2, p3: number?)
    if p1 then
        task.spawn(function()
            if not p1 or not p1.Parent then
                return
            end

            local Position = p1.Position
            local v2 = n1
            local count = p3 or 20

            task.wait(1)

            for _ = 1, count do
                if p1 and p1.Parent and p1.Visible and v2 == n1 and (not p2 or p2.IdleEnabled ~= false) then
                    task.wait(1)

                    if p1 and p1.Parent and p1.Visible and v2 == n1 then
                        if p2 then
                            if p2.IdleEnabled ~= false then
                                local position = Position + UDim2.new(0, 0, -0.05, 0)
                                local v3 = Position + UDim2.new(0, 0, 0.02, 0)
                                local tween = TweenService:Create(
                                    p1,
                                    TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                                    {
                                        Position = position
                                    }
                                )

                                if tween then
                                    table.insert(t4, tween)
                                end

                                local tween2 = TweenService:Create(
                                    p1,
                                    TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                                    {
                                        Position = v3
                                    }
                                )

                                if tween2 then
                                    table.insert(t4, tween2)
                                end

                                local tween3 = TweenService:Create(
                                    p1,
                                    TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                                    {
                                        Position = Position
                                    }
                                )

                                if tween3 then
                                    table.insert(t4, tween3)
                                end

                                tween:Play()
                                tween.Completed:Wait()

                                if p1 then
                                    if p1.Parent then
                                        if p1.Visible then
                                            if v2 == n1 then
                                                if p2 then
                                                    if p2.IdleEnabled ~= false then
                                                        tween2:Play()
                                                        tween2.Completed:Wait()

                                                        if p1 then
                                                            if p1.Parent then
                                                                if p1.Visible then
                                                                    if v2 == n1 then
                                                                        if p2 then
                                                                            if p2.IdleEnabled ~= false then
                                                                                tween3:Play()
                                                                                tween3.Completed:Wait()

                                                                                if p1 then
                                                                                    if p1.Parent then
                                                                                        if p1.Visible then
                                                                                            if v2 == n1 then
                                                                                                if p2 then
                                                                                                    if p2.IdleEnabled ~= false then
                                                                                                        task.wait(0.6000000000000001)

                                                                                                        if v2 == n1 then
                                                                                                            continue
                                                                                                        end
                                                                                                        break
                                                                                                    end
                                                                                                    break
                                                                                                end

                                                                                                task.wait(0.6000000000000001)

                                                                                                if v2 == n1 then
                                                                                                    continue
                                                                                                end
                                                                                                break
                                                                                            end
                                                                                            break
                                                                                        end
                                                                                        break
                                                                                    end
                                                                                    break
                                                                                end
                                                                                break
                                                                            end
                                                                            break
                                                                        end

                                                                        tween3:Play()
                                                                        tween3.Completed:Wait()

                                                                        if p1 then
                                                                            if p1.Parent then
                                                                                if p1.Visible then
                                                                                    if v2 == n1 then
                                                                                        if p2 then
                                                                                            if p2.IdleEnabled ~= false then
                                                                                                task.wait(0.6000000000000001)

                                                                                                if v2 == n1 then
                                                                                                    continue
                                                                                                end
                                                                                                break
                                                                                            end
                                                                                            break
                                                                                        end

                                                                                        task.wait(0.6000000000000001)

                                                                                        if v2 == n1 then
                                                                                            continue
                                                                                        end
                                                                                        break
                                                                                    end
                                                                                    break
                                                                                end
                                                                                break
                                                                            end
                                                                            break
                                                                        end
                                                                        break
                                                                    end
                                                                    break
                                                                end
                                                                break
                                                            end
                                                            break
                                                        end
                                                        break
                                                    end
                                                    break
                                                end

                                                tween2:Play()
                                                tween2.Completed:Wait()

                                                if p1 then
                                                    if p1.Parent then
                                                        if p1.Visible then
                                                            if v2 == n1 then
                                                                if p2 then
                                                                    if p2.IdleEnabled ~= false then
                                                                        tween3:Play()
                                                                        tween3.Completed:Wait()

                                                                        if p1 then
                                                                            if p1.Parent then
                                                                                if p1.Visible then
                                                                                    if v2 == n1 then
                                                                                        if p2 then
                                                                                            if p2.IdleEnabled ~= false then
                                                                                                task.wait(0.6000000000000001)

                                                                                                if v2 == n1 then
                                                                                                    continue
                                                                                                end
                                                                                                break
                                                                                            end
                                                                                            break
                                                                                        end

                                                                                        task.wait(0.6000000000000001)

                                                                                        if v2 == n1 then
                                                                                            continue
                                                                                        end
                                                                                        break
                                                                                    end
                                                                                    break
                                                                                end
                                                                                break
                                                                            end
                                                                            break
                                                                        end
                                                                        break
                                                                    end
                                                                    break
                                                                end

                                                                tween3:Play()
                                                                tween3.Completed:Wait()

                                                                if p1 then
                                                                    if p1.Parent then
                                                                        if p1.Visible then
                                                                            if v2 == n1 then
                                                                                if p2 then
                                                                                    if p2.IdleEnabled ~= false then
                                                                                        task.wait(0.6000000000000001)

                                                                                        if v2 == n1 then
                                                                                            continue
                                                                                        end
                                                                                        break
                                                                                    end
                                                                                    break
                                                                                end

                                                                                task.wait(0.6000000000000001)

                                                                                if v2 == n1 then
                                                                                    continue
                                                                                end
                                                                                break
                                                                            end
                                                                            break
                                                                        end
                                                                        break
                                                                    end
                                                                    break
                                                                end
                                                                break
                                                            end
                                                            break
                                                        end
                                                        break
                                                    end
                                                    break
                                                end
                                                break
                                            end
                                            break
                                        end
                                        break
                                    end
                                    break
                                end
                                break
                            end
                            break
                        end

                        local position = Position + UDim2.new(0, 0, -0.05, 0)
                        local v3 = Position + UDim2.new(0, 0, 0.02, 0)
                        local tween = TweenService:Create(
                            p1,
                            TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                            {
                                Position = position
                            }
                        )

                        if tween then
                            table.insert(t4, tween)
                        end

                        local tween2 = TweenService:Create(
                            p1,
                            TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                            {
                                Position = v3
                            }
                        )

                        if tween2 then
                            table.insert(t4, tween2)
                        end

                        local tween3 = TweenService:Create(
                            p1,
                            TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                            {
                                Position = Position
                            }
                        )

                        if tween3 then
                            table.insert(t4, tween3)
                        end

                        tween:Play()
                        tween.Completed:Wait()

                        if p1 and p1.Parent and p1.Visible and v2 == n1 and (not p2 or p2.IdleEnabled ~= false) then
                            tween2:Play()
                            tween2.Completed:Wait()

                            if p1 and p1.Parent and p1.Visible and v2 == n1 and (not p2 or p2.IdleEnabled ~= false) then
                                tween3:Play()
                                tween3.Completed:Wait()

                                if p1 and p1.Parent and p1.Visible and v2 == n1 and (not p2 or p2.IdleEnabled ~= false) then
                                    task.wait(0.6000000000000001)

                                    if v2 ~= n1 then
                                        break
                                    end
                                else
                                    break
                                end
                            else
                                break
                            end
                        else
                            break
                        end
                    else
                        break
                    end
                else
                    break
                end
            end
        end)
    end
end

local function hoveranimation(p4, p5)
    if p4 then
        task.spawn(function()
            if not p4 or not p4.Parent then
                return
            end

            local Position = p4.Position
            local udim2 = UDim2.new(0, 0, 0, 4)
            local v4 = n1
            local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            local tweenInfo2 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

            for _ = 1, 20 do
                if p4 and p4.Parent and p4.Visible and v4 == n1 then
                    if p5 then
                        if p5.IdleEnabled ~= false then
                            local tween = TweenService:Create(p4, tweenInfo, {
                                Position = Position + udim2
                            })

                            if tween then
                                table.insert(t4, tween)
                            end

                            tween:Play()
                            tween.Completed:Wait()
                            task.wait(1)

                            if p4 then
                                if p4.Parent then
                                    if p4.Visible then
                                        if v4 == n1 then
                                            if p5 then
                                                if p5.IdleEnabled ~= false then
                                                    local tween2 = TweenService:Create(p4, tweenInfo2, {
                                                        Position = Position
                                                    })

                                                    if tween2 then
                                                        table.insert(t4, tween2)
                                                    end

                                                    tween2:Play()
                                                    tween2.Completed:Wait()

                                                    if p4 then
                                                        if p4.Parent then
                                                            if p4.Visible then
                                                                if v4 ~= n1 then
                                                                    break
                                                                end

                                                                if p5 then
                                                                    if p5.IdleEnabled == false then
                                                                        break
                                                                    end
                                                                end
                                                            else
                                                                break
                                                            end
                                                        else
                                                            break
                                                        end
                                                    else
                                                        break
                                                    end
                                                else
                                                    break
                                                end
                                            else
                                                local tween2 = TweenService:Create(p4, tweenInfo2, {
                                                    Position = Position
                                                })

                                                if tween2 then
                                                    table.insert(t4, tween2)
                                                end

                                                tween2:Play()
                                                tween2.Completed:Wait()

                                                if p4 then
                                                    if p4.Parent then
                                                        if p4.Visible then
                                                            if v4 ~= n1 then
                                                                break
                                                            end

                                                            if p5 then
                                                                if p5.IdleEnabled == false then
                                                                    break
                                                                end
                                                            end
                                                        else
                                                            break
                                                        end
                                                    else
                                                        break
                                                    end
                                                else
                                                    break
                                                end
                                            end
                                        else
                                            break
                                        end
                                    else
                                        break
                                    end
                                else
                                    break
                                end
                            else
                                break
                            end
                        else
                            break
                        end
                    else
                        local tween = TweenService:Create(p4, tweenInfo, {
                            Position = Position + udim2
                        })

                        if tween then
                            table.insert(t4, tween)
                        end

                        tween:Play()
                        tween.Completed:Wait()
                        task.wait(1)

                        if p4 and p4.Parent and p4.Visible and v4 == n1 then
                            if p5 then
                                if p5.IdleEnabled ~= false then
                                    local tween2 = TweenService:Create(p4, tweenInfo2, {
                                        Position = Position
                                    })

                                    if tween2 then
                                        table.insert(t4, tween2)
                                    end

                                    tween2:Play()
                                    tween2.Completed:Wait()

                                    if p4 then
                                        if p4.Parent then
                                            if p4.Visible then
                                                if v4 ~= n1 then
                                                    break
                                                end

                                                if p5 then
                                                    if p5.IdleEnabled == false then
                                                        break
                                                    end
                                                end
                                            else
                                                break
                                            end
                                        else
                                            break
                                        end
                                    else
                                        break
                                    end
                                else
                                    break
                                end
                            else
                                local tween2 = TweenService:Create(p4, tweenInfo2, {
                                    Position = Position
                                })

                                if tween2 then
                                    table.insert(t4, tween2)
                                end

                                tween2:Play()
                                tween2.Completed:Wait()

                                if not (p4 and p4.Parent and p4.Visible) or v4 ~= n1 or p5 and p5.IdleEnabled == false then
                                    break
                                end
                            end
                        else
                            break
                        end
                    end
                else
                    break
                end
            end
        end)
    end
end

GrantReward.OnClientEvent:Connect(function(p6: string, p7: number)
    if p6 == "2xCash" and typeof(p7) == "number" then
        Notification.new({
            Style = "Gift",
            Text = "You've Earned " .. tostring(p7 / 60) .. " min of 20% more CASH!"
        })
    end
end)

local function refreshPlacementStatus(p8: string, p9: boolean?)
    local v5 = t1[p8]

    if not v5 then
        return
    end

    local Config = v5.Config

    if not Config then
        return
    end

    local AdPlacementID = Config.AdPlacementID

    if not AdPlacementID or not GetAdPlacementStatus then
        return
    end

    if not p9 then
        local v8 = t3[p8]

        if v8 and v8.result then
            return
        end
    end

    local ok, result = pcall(function()
        return GetAdPlacementStatus:InvokeServer(AdPlacementID)
    end)

    if not (ok and result) or typeof(result) ~= "table" then
        warn("[AdClientDebug] refreshPlacementStatus RF failed for", p8, "err=", result)
        t3[p8] = {
            result = {
                allowed = false,
                cooldown = 0,
                limit = 0,
                used = 0
            },
            lastUpdate = os.time()
        }

        return
    end

    t3[p8] = {
        result = result,
        lastUpdate = os.time()
    }
    Config.ClaimString = result.claimString or Config.ClaimString
    Config.ItemName = result.itemName or Config.ItemName
    Config.Cooldown = result.cooldown or 0

    local t5 = t2[p8]

    if not t5 then
        t5 = {
            claimCount = 0,
            firstClaimAt = nil,
            lastClaimAt = nil,
            serverUsed = result.used,
            serverLimit = result.limit
        }
    else
        t5.claimCount = t5.claimCount or 0
        t5.serverUsed = result.used
        t5.serverLimit = result.limit
    end

    t2[p8] = t5

    local v6 = tonumber(t5.serverUsed) or 0
    local v7 = tonumber(t5.serverLimit) or 0

    AdDebugPrint(string.format("Placement %s Claims %d/%d", p8, v6, v7))
end

local function applyVisibilityToButton(button, visible: boolean)
    local Button = button.Button

    if not Button or not Button.Parent then
        return
    end

    if Button.Visible ~= visible then
        AdDebugPrint("applyVisibilityToButton for", Button:GetFullName(), "shouldShow=", visible)
    end

    Button.Visible = visible

    local MoveFrame = button.MoveFrame
    local OriginalPos = button.OriginalPos
    local TargetPos = button.TargetPos
    local MoveTime = button.MoveTime
    local MoveOnLoad = button.MoveOnLoad
    local AnimateFrame = button.AnimateFrame

    CancelAllIdleTweens()

    if MoveFrame and OriginalPos and TargetPos then
        if visible then
            if button.IsShown then
                return
            end

            button.IsShown = true
            button.IdleEnabled = true
            button.IsActive = true

            if MoveOnLoad and MoveFrame.Position ~= TargetPos then
                local v9 = tweenGuiPosition(MoveFrame, TargetPos, MoveTime)

                if v9 then
                    v9.Completed:Connect(function()
                        if not button.IsActive then
                            AdDebugPrint(MoveFrame.Name, "SHOW tween completed but IsActive=false; skipping idle")
                        else
                            if AnimateFrame and AnimateFrame.Parent then
                                local v10 = AnimateFrame
                                local v11 = button

                                if v10 then
                                    local n2 = 20

                                    task.spawn(function()
                                        if not v10 or not v10.Parent then
                                            return
                                        end

                                        local Position = v10.Position
                                        local v2 = n1
                                        local count = n2 or 20

                                        task.wait(1)

                                        for _ = 1, count do
                                            if v10
                                                and v10.Parent
                                                and v10.Visible
                                                and v2 == n1
                                                and (not v11 or v11.IdleEnabled ~= false) then
                                                task.wait(1)

                                                if v10 and v10.Parent and v10.Visible and v2 == n1 then
                                                    if v11 then
                                                        if v11.IdleEnabled ~= false then
                                                            local position = Position + UDim2.new(0, 0, -0.05, 0)
                                                            local v3 = Position + UDim2.new(0, 0, 0.02, 0)
                                                            local tween = TweenService:Create(
                                                                v10,
                                                                TweenInfo.new(
                                                                    0.15,
                                                                    Enum.EasingStyle.Quad,
                                                                    Enum.EasingDirection.Out
                                                                ),
                                                                {
                                                                    Position = position
                                                                }
                                                            )

                                                            if tween then
                                                                table.insert(t4, tween)
                                                            end

                                                            local tween2 = TweenService:Create(
                                                                v10,
                                                                TweenInfo.new(
                                                                    0.15,
                                                                    Enum.EasingStyle.Quad,
                                                                    Enum.EasingDirection.In
                                                                ),
                                                                {
                                                                    Position = v3
                                                                }
                                                            )

                                                            if tween2 then
                                                                table.insert(t4, tween2)
                                                            end

                                                            local tween3 = TweenService:Create(
                                                                v10,
                                                                TweenInfo.new(
                                                                    0.1,
                                                                    Enum.EasingStyle.Quad,
                                                                    Enum.EasingDirection.Out
                                                                ),
                                                                {
                                                                    Position = Position
                                                                }
                                                            )

                                                            if tween3 then
                                                                table.insert(t4, tween3)
                                                            end

                                                            tween:Play()
                                                            tween.Completed:Wait()

                                                            if v10 then
                                                                if v10.Parent then
                                                                    if v10.Visible then
                                                                        if v2 == n1 then
                                                                            if v11 then
                                                                                if v11.IdleEnabled ~= false then
                                                                                    tween2:Play()
                                                                                    tween2.Completed:Wait()

                                                                                    if v10 then
                                                                                        if v10.Parent then
                                                                                            if v10.Visible then
                                                                                                if v2 == n1 then
                                                                                                    if v11 then
                                                                                                        if v11.IdleEnabled ~= false then
                                                                                                            tween3:Play()
                                                                                                            tween3.Completed:Wait()

                                                                                                            if v10 then
                                                                                                                if v10.Parent then
                                                                                                                    if v10.Visible then
                                                                                                                        if v2 == n1 then
                                                                                                                            if v11 then
                                                                                                                                if v11.IdleEnabled ~= false then
                                                                                                                                    task.wait(0.6000000000000001)

                                                                                                                                    if v2 == n1 then
                                                                                                                                        continue
                                                                                                                                    end
                                                                                                                                    break
                                                                                                                                end
                                                                                                                                break
                                                                                                                            end

                                                                                                                            task.wait(0.6000000000000001)

                                                                                                                            if v2 == n1 then
                                                                                                                                continue
                                                                                                                            end
                                                                                                                            break
                                                                                                                        end
                                                                                                                        break
                                                                                                                    end
                                                                                                                    break
                                                                                                                end
                                                                                                                break
                                                                                                            end
                                                                                                            break
                                                                                                        end
                                                                                                        break
                                                                                                    end

                                                                                                    tween3:Play()
                                                                                                    tween3.Completed:Wait()

                                                                                                    if v10 then
                                                                                                        if v10.Parent then
                                                                                                            if v10.Visible then
                                                                                                                if v2 == n1 then
                                                                                                                    if v11 then
                                                                                                                        if v11.IdleEnabled ~= false then
                                                                                                                            task.wait(0.6000000000000001)

                                                                                                                            if v2 == n1 then
                                                                                                                                continue
                                                                                                                            end
                                                                                                                            break
                                                                                                                        end
                                                                                                                        break
                                                                                                                    end

                                                                                                                    task.wait(0.6000000000000001)

                                                                                                                    if v2 == n1 then
                                                                                                                        continue
                                                                                                                    end
                                                                                                                    break
                                                                                                                end
                                                                                                                break
                                                                                                            end
                                                                                                            break
                                                                                                        end
                                                                                                        break
                                                                                                    end
                                                                                                    break
                                                                                                end
                                                                                                break
                                                                                            end
                                                                                            break
                                                                                        end
                                                                                        break
                                                                                    end
                                                                                    break
                                                                                end
                                                                                break
                                                                            end

                                                                            tween2:Play()
                                                                            tween2.Completed:Wait()

                                                                            if v10 then
                                                                                if v10.Parent then
                                                                                    if v10.Visible then
                                                                                        if v2 == n1 then
                                                                                            if v11 then
                                                                                                if v11.IdleEnabled ~= false then
                                                                                                    tween3:Play()
                                                                                                    tween3.Completed:Wait()

                                                                                                    if v10 then
                                                                                                        if v10.Parent then
                                                                                                            if v10.Visible then
                                                                                                                if v2 == n1 then
                                                                                                                    if v11 then
                                                                                                                        if v11.IdleEnabled ~= false then
                                                                                                                            task.wait(0.6000000000000001)

                                                                                                                            if v2 == n1 then
                                                                                                                                continue
                                                                                                                            end
                                                                                                                            break
                                                                                                                        end
                                                                                                                        break
                                                                                                                    end

                                                                                                                    task.wait(0.6000000000000001)

                                                                                                                    if v2 == n1 then
                                                                                                                        continue
                                                                                                                    end
                                                                                                                    break
                                                                                                                end
                                                                                                                break
                                                                                                            end
                                                                                                            break
                                                                                                        end
                                                                                                        break
                                                                                                    end
                                                                                                    break
                                                                                                end
                                                                                                break
                                                                                            end

                                                                                            tween3:Play()
                                                                                            tween3.Completed:Wait()

                                                                                            if v10 then
                                                                                                if v10.Parent then
                                                                                                    if v10.Visible then
                                                                                                        if v2 == n1 then
                                                                                                            if v11 then
                                                                                                                if v11.IdleEnabled ~= false then
                                                                                                                    task.wait(0.6000000000000001)

                                                                                                                    if v2 == n1 then
                                                                                                                        continue
                                                                                                                    end
                                                                                                                    break
                                                                                                                end
                                                                                                                break
                                                                                                            end

                                                                                                            task.wait(0.6000000000000001)

                                                                                                            if v2 == n1 then
                                                                                                                continue
                                                                                                            end
                                                                                                            break
                                                                                                        end
                                                                                                        break
                                                                                                    end
                                                                                                    break
                                                                                                end
                                                                                                break
                                                                                            end
                                                                                            break
                                                                                        end
                                                                                        break
                                                                                    end
                                                                                    break
                                                                                end
                                                                                break
                                                                            end
                                                                            break
                                                                        end
                                                                        break
                                                                    end
                                                                    break
                                                                end
                                                                break
                                                            end
                                                            break
                                                        end
                                                        break
                                                    end

                                                    local position = Position + UDim2.new(0, 0, -0.05, 0)
                                                    local v3 = Position + UDim2.new(0, 0, 0.02, 0)
                                                    local tween = TweenService:Create(
                                                        v10,
                                                        TweenInfo.new(
                                                            0.15,
                                                            Enum.EasingStyle.Quad,
                                                            Enum.EasingDirection.Out
                                                        ),
                                                        {
                                                            Position = position
                                                        }
                                                    )

                                                    if tween then
                                                        table.insert(t4, tween)
                                                    end

                                                    local tween2 = TweenService:Create(
                                                        v10,
                                                        TweenInfo.new(
                                                            0.15,
                                                            Enum.EasingStyle.Quad,
                                                            Enum.EasingDirection.In
                                                        ),
                                                        {
                                                            Position = v3
                                                        }
                                                    )

                                                    if tween2 then
                                                        table.insert(t4, tween2)
                                                    end

                                                    local tween3 = TweenService:Create(
                                                        v10,
                                                        TweenInfo.new(
                                                            0.1,
                                                            Enum.EasingStyle.Quad,
                                                            Enum.EasingDirection.Out
                                                        ),
                                                        {
                                                            Position = Position
                                                        }
                                                    )

                                                    if tween3 then
                                                        table.insert(t4, tween3)
                                                    end

                                                    tween:Play()
                                                    tween.Completed:Wait()

                                                    if v10
                                                        and v10.Parent
                                                        and v10.Visible
                                                        and v2 == n1
                                                        and (not v11 or v11.IdleEnabled ~= false) then
                                                        tween2:Play()
                                                        tween2.Completed:Wait()

                                                        if v10
                                                            and v10.Parent
                                                            and v10.Visible
                                                            and v2 == n1
                                                            and (not v11 or v11.IdleEnabled ~= false) then
                                                            tween3:Play()
                                                            tween3.Completed:Wait()

                                                            if v10
                                                                and v10.Parent
                                                                and v10.Visible
                                                                and v2 == n1
                                                                and (not v11 or v11.IdleEnabled ~= false) then
                                                                task.wait(0.6000000000000001)

                                                                if v2 ~= n1 then
                                                                    break
                                                                end
                                                            else
                                                                break
                                                            end
                                                        else
                                                            break
                                                        end
                                                    else
                                                        break
                                                    end
                                                else
                                                    break
                                                end
                                            else
                                                break
                                            end
                                        end
                                    end)
                                end
                            end

                            if MoveFrame and MoveFrame.Parent then
                                local v12 = MoveFrame
                                local v13 = button

                                if v12 then
                                    task.spawn(function()
                                        if not v12 or not v12.Parent then
                                            return
                                        end

                                        local Position = v12.Position
                                        local udim2 = UDim2.new(0, 0, 0, 4)
                                        local v4 = n1
                                        local tweenInfo = TweenInfo.new(
                                            0.5,
                                            Enum.EasingStyle.Quad,
                                            Enum.EasingDirection.Out
                                        )
                                        local tweenInfo2 = TweenInfo.new(
                                            0.5,
                                            Enum.EasingStyle.Quad,
                                            Enum.EasingDirection.In
                                        )

                                        for _ = 1, 20 do
                                            if v12 and v12.Parent and v12.Visible and v4 == n1 then
                                                if v13 then
                                                    if v13.IdleEnabled ~= false then
                                                        local tween = TweenService:Create(v12, tweenInfo, {
                                                            Position = Position + udim2
                                                        })

                                                        if tween then
                                                            table.insert(t4, tween)
                                                        end

                                                        tween:Play()
                                                        tween.Completed:Wait()
                                                        task.wait(1)

                                                        if v12 then
                                                            if v12.Parent then
                                                                if v12.Visible then
                                                                    if v4 == n1 then
                                                                        if v13 then
                                                                            if v13.IdleEnabled ~= false then
                                                                                local tween2 = TweenService:Create(v12, tweenInfo2, {
                                                                                    Position = Position
                                                                                })

                                                                                if tween2 then
                                                                                    table.insert(t4, tween2)
                                                                                end

                                                                                tween2:Play()
                                                                                tween2.Completed:Wait()

                                                                                if v12 then
                                                                                    if v12.Parent then
                                                                                        if v12.Visible then
                                                                                            if v4 ~= n1 then
                                                                                                break
                                                                                            end

                                                                                            if v13 then
                                                                                                if v13.IdleEnabled == false then
                                                                                                    break
                                                                                                end
                                                                                            end
                                                                                        else
                                                                                            break
                                                                                        end
                                                                                    else
                                                                                        break
                                                                                    end
                                                                                else
                                                                                    break
                                                                                end
                                                                            else
                                                                                break
                                                                            end
                                                                        else
                                                                            local tween2 = TweenService:Create(v12, tweenInfo2, {
                                                                                Position = Position
                                                                            })

                                                                            if tween2 then
                                                                                table.insert(t4, tween2)
                                                                            end

                                                                            tween2:Play()
                                                                            tween2.Completed:Wait()

                                                                            if v12 then
                                                                                if v12.Parent then
                                                                                    if v12.Visible then
                                                                                        if v4 ~= n1 then
                                                                                            break
                                                                                        end

                                                                                        if v13 then
                                                                                            if v13.IdleEnabled == false then
                                                                                                break
                                                                                            end
                                                                                        end
                                                                                    else
                                                                                        break
                                                                                    end
                                                                                else
                                                                                    break
                                                                                end
                                                                            else
                                                                                break
                                                                            end
                                                                        end
                                                                    else
                                                                        break
                                                                    end
                                                                else
                                                                    break
                                                                end
                                                            else
                                                                break
                                                            end
                                                        else
                                                            break
                                                        end
                                                    else
                                                        break
                                                    end
                                                else
                                                    local tween = TweenService:Create(v12, tweenInfo, {
                                                        Position = Position + udim2
                                                    })

                                                    if tween then
                                                        table.insert(t4, tween)
                                                    end

                                                    tween:Play()
                                                    tween.Completed:Wait()
                                                    task.wait(1)

                                                    if v12 and v12.Parent and v12.Visible and v4 == n1 then
                                                        if v13 then
                                                            if v13.IdleEnabled ~= false then
                                                                local tween2 = TweenService:Create(v12, tweenInfo2, {
                                                                    Position = Position
                                                                })

                                                                if tween2 then
                                                                    table.insert(t4, tween2)
                                                                end

                                                                tween2:Play()
                                                                tween2.Completed:Wait()

                                                                if v12 then
                                                                    if v12.Parent then
                                                                        if v12.Visible then
                                                                            if v4 ~= n1 then
                                                                                break
                                                                            end

                                                                            if v13 then
                                                                                if v13.IdleEnabled == false then
                                                                                    break
                                                                                end
                                                                            end
                                                                        else
                                                                            break
                                                                        end
                                                                    else
                                                                        break
                                                                    end
                                                                else
                                                                    break
                                                                end
                                                            else
                                                                break
                                                            end
                                                        else
                                                            local tween2 = TweenService:Create(v12, tweenInfo2, {
                                                                Position = Position
                                                            })

                                                            if tween2 then
                                                                table.insert(t4, tween2)
                                                            end

                                                            tween2:Play()
                                                            tween2.Completed:Wait()

                                                            if not (v12 and v12.Parent and v12.Visible)
                                                                or v4 ~= n1
                                                                or v13 and v13.IdleEnabled == false then
                                                                break
                                                            end
                                                        end
                                                    else
                                                        break
                                                    end
                                                end
                                            else
                                                break
                                            end
                                        end
                                    end)
                                end
                            end
                        end
                    end)
                end
            end
        else
            if not button.IsShown then
                return
            end

            button.IsShown = false
            button.IdleEnabled = false
            button.IsActive = false
            tweenGuiPosition(MoveFrame, OriginalPos, MoveTime)
        end
    end
end

local function evaluatePlacementVisibility(placementKey: string)
    local v14 = t1[placementKey]

    if not v14 then
        return
    end

    local Config = v14.Config

    if not Config then
        return
    end

    local v15 = t2[placementKey]
    local lastClaimAt = v15 and v15.lastClaimAt or nil
    local AdState

    if not GetAdState then
        warn("WatchAdButtonController: GetAdState not set")
        AdState = false
    else
        local AdState2, _ = GetAdState()

        AdState = AdState2
    end

    local visible = AdState
    local v16 = os.time()
    local v17 = tonumber(Config.Cooldown) or 0

    if lastClaimAt and v17 > 0 and v16 - lastClaimAt < v17 then
        AdDebugPrint("Placement", placementKey, "hidden due to local cooldown; remaining=", v17 - (v16 - lastClaimAt))

        for _, button in ipairs(v14.buttons) do
            local Button = button.Button

            if Button and Button.Parent then
                if Button.Visible ~= false then
                    AdDebugPrint("applyVisibilityToButton for", Button:GetFullName(), "shouldShow=", false)
                end

                Button.Visible = false

                local MoveFrame = button.MoveFrame
                local OriginalPos = button.OriginalPos
                local TargetPos = button.TargetPos
                local MoveTime = button.MoveTime

                CancelAllIdleTweens()

                if MoveFrame and OriginalPos and TargetPos and button.IsShown then
                    button.IsShown = false
                    button.IdleEnabled = false
                    button.IsActive = false
                    tweenGuiPosition(MoveFrame, OriginalPos, MoveTime)
                end
            end
        end

        return
    end

    refreshPlacementStatus(placementKey, true)

    local v18 = t3[placementKey]

    if not v18 or not v18.result then
        visible = false
    else
        local result = v18.result

        if result.allowed ~= true then
            AdDebugPrint("Placement", placementKey, "serverAllowed=false; hiding")
            visible = false
        end

        Config.Cooldown = result.cooldown or Config.Cooldown or 0

        local _ = tonumber(Config.Cooldown) or 0
    end

    local v19 = t2[placementKey]
    local claimCount = v19 and v19.claimCount or 0
    local serverLimit = v19 and v19.serverLimit or 0

    if visible and serverLimit > 0 and serverLimit <= claimCount then
        AdDebugPrint("Placement", placementKey, "exceeded serverLimit; hiding", claimCount, "/", serverLimit)
        visible = false
    end

    for _, button in ipairs(v14.buttons) do
        applyVisibilityToButton(button, visible)
    end
end

local function evaluateAllPlacementButtonsInternal()
    for placementKey, _ in pairs(t1) do
        evaluatePlacementVisibility(placementKey)
    end
end

local function connectclaimbutton(instance)
    local Parent = instance.Parent

    if Parent and Parent:IsA("GuiButton") then
        local AdPlacementID = instance:GetAttribute("AdPlacementID")
        local str = tostring(AdPlacementID or Parent:GetFullName())
        local MoveFrame = instance:FindFirstChild("MoveFrame")
        local AnimateFrame = instance:FindFirstChild("AnimateFrame")
        local Value, Pos, Position
        local moveOnLoad = false
        local moveTime, Value2

        if MoveFrame and MoveFrame:IsA("ObjectValue") then
            local Value3 = MoveFrame.Value

            if Value3 and Value3:IsA("GuiObject") then
                local Pos2 = MoveFrame:GetAttribute("Pos")

                if typeof(Pos2) == "UDim2" then
                    Value = Value3
                    Pos = Pos2
                    Position = Value3.Position

                    local MoveTime = MoveFrame:GetAttribute("MoveTime")

                    if typeof(MoveTime) == "number" and MoveTime > 0 then
                        moveTime = MoveTime
                    end

                    local MoveTime2 = instance:GetAttribute("MoveTime")

                    if not moveTime and typeof(MoveTime2) == "number" and MoveTime2 > 0 then
                        moveTime = MoveTime2
                    end

                    local MoveOnLoad = MoveFrame:GetAttribute("MoveOnLoad")

                    if typeof(MoveOnLoad) == "boolean" and MoveOnLoad == true then
                        moveOnLoad = true
                    end
                else
                    warn("MoveFrame on", instance:GetFullName(), "missing or invalid Pos attribute")
                end
            end
        end

        if AnimateFrame and AnimateFrame:IsA("ObjectValue") then
            local Value3 = AnimateFrame.Value

            if Value3 and Value3:IsA("GuiObject") then
                Value2 = Value3
            else
                warn("AnimateFrame on", instance:GetFullName(), "missing or invalid GuiObject value")
            end
        end

        local Name = Value and Value.Name or Parent.Name

        if Value then
            AdDebugPrint(
                "Binding prompt",
                Name,
                "to frame",
                Value:GetFullName(),
                "origPos=",
                tostring(Position),
                "targetPos=",
                (tostring(Pos))
            )
            Value.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        end

        if not t1[str] then
            t1[str] = {
                buttons = {},
                Config = {
                    ClaimString = nil,
                    ItemName = nil,
                    Cooldown = 0,
                    AdPlacementID = AdPlacementID,
                    PromptName = Name
                }
            }
        end

        local button = {
            IsShown = false,
            IdleEnabled = false,
            IsActive = false,
            activeTween = nil,
            Button = Parent,
            MoveFrame = Value,
            OriginalPos = Position,
            TargetPos = Pos,
            MoveOnLoad = moveOnLoad,
            MoveTime = moveTime,
            AnimateFrame = Value2
        }
        local MoveOnSignal = instance:FindFirstChild("MoveOnSignal")

        if MoveOnSignal and MoveOnSignal:IsA("ObjectValue") and Value and Pos then
            local Value3 = MoveOnSignal.Value

            if Value3 and Value3:IsA("BindableEvent") then
                local StringReq = MoveOnSignal:GetAttribute("StringReq")

                if typeof(StringReq) == "string" and StringReq ~= "" then
                    AdDebugPrint("Binding MoveOnSignal for", Name, "StringReq=", StringReq, "signal=", Value3.Name)
                    Value3.Event:Connect(function(p10: string?)
                        AdDebugPrint(("%s MoveOnSignal fired, teamName=%s"):format(Name, (tostring(p10))))

                        if p10 == nil then
                            AdDebugPrint(("%s HIDE requested"):format(Name))

                            if Value and Position then
                                button.IsActive = false
                                button.IdleEnabled = false
                                button.IsShown = false
                                n1 += 1

                                if button.activeTween then
                                    pcall(function()
                                        button.activeTween:Cancel()
                                    end)
                                    button.activeTween = nil
                                end

                                local tween = TweenService:Create(
                                    Value,
                                    TweenInfo.new(moveTime or 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
                                    {
                                        Position = Position
                                    }
                                )

                                button.activeTween = tween
                                tween.Completed:Connect(function()
                                    if button.activeTween == tween then
                                        button.activeTween = nil
                                    end

                                    AdDebugPrint(("%s HIDE completed; final Position=%s AbsPos=%s"):format(
                                        Name,
                                        tostring(Value.Position),
                                        (tostring(Value.AbsolutePosition))
                                    ))
                                end)
                                tween:Play()
                            else
                                AdDebugPrint(("%s CANNOT HIDE – linkedFrame=%s originalPos=%s"):format(
                                    Name,
                                    tostring(Value),
                                    (tostring(Position))
                                ))
                            end
                        elseif p10 == StringReq then
                            AdDebugPrint(("%s SHOW requested for key=%s; button.Visible=%s"):format(
                                Name,
                                tostring(p10),
                                (tostring(Parent.Visible))
                            ))

                            if not Parent.Visible then
                                AdDebugPrint(("%s SHOW skipped – button not visible (EvaluatePlacementVisibility hid it)"):format(Name))

                                return
                            end

                            n1 += 1

                            if button.activeTween then
                                pcall(function()
                                    button.activeTween:Cancel()
                                end)
                                button.activeTween = nil
                            end

                            button.IsActive = true
                            button.IsShown = true

                            local tween2 = TweenService:Create(
                                Value,
                                TweenInfo.new(moveTime or 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
                                {
                                    Position = Pos
                                }
                            )

                            button.activeTween = tween2
                            tween2.Completed:Connect(function()
                                if button.activeTween == tween2 then
                                    button.activeTween = nil
                                end

                                if not button.IsActive then
                                    AdDebugPrint(("%s SHOW completed but IsActive=false; skipping idle and final move"):format(Name))
                                else
                                    button.IdleEnabled = true

                                    if Value2 and Value2.Parent then
                                        local v21 = Value2
                                        local v22 = button

                                        if v21 then
                                            local n3 = 20

                                            task.spawn(function()
                                                if not v21 or not v21.Parent then
                                                    return
                                                end

                                                local Position = v21.Position
                                                local v2 = n1
                                                local count = n3 or 20

                                                task.wait(1)

                                                for _ = 1, count do
                                                    if v21
                                                        and v21.Parent
                                                        and v21.Visible
                                                        and v2 == n1
                                                        and (not v22 or v22.IdleEnabled ~= false) then
                                                        task.wait(1)

                                                        if v21 and v21.Parent and v21.Visible and v2 == n1 then
                                                            if v22 then
                                                                if v22.IdleEnabled ~= false then
                                                                    local position = Position + UDim2.new(0, 0, -0.05, 0)
                                                                    local v3 = Position + UDim2.new(0, 0, 0.02, 0)
                                                                    local tween = TweenService:Create(
                                                                        v21,
                                                                        TweenInfo.new(
                                                                            0.15,
                                                                            Enum.EasingStyle.Quad,
                                                                            Enum.EasingDirection.Out
                                                                        ),
                                                                        {
                                                                            Position = position
                                                                        }
                                                                    )

                                                                    if tween then
                                                                        table.insert(t4, tween)
                                                                    end

                                                                    local tween2 = TweenService:Create(
                                                                        v21,
                                                                        TweenInfo.new(
                                                                            0.15,
                                                                            Enum.EasingStyle.Quad,
                                                                            Enum.EasingDirection.In
                                                                        ),
                                                                        {
                                                                            Position = v3
                                                                        }
                                                                    )

                                                                    if tween2 then
                                                                        table.insert(t4, tween2)
                                                                    end

                                                                    local tween3 = TweenService:Create(
                                                                        v21,
                                                                        TweenInfo.new(
                                                                            0.1,
                                                                            Enum.EasingStyle.Quad,
                                                                            Enum.EasingDirection.Out
                                                                        ),
                                                                        {
                                                                            Position = Position
                                                                        }
                                                                    )

                                                                    if tween3 then
                                                                        table.insert(t4, tween3)
                                                                    end

                                                                    tween:Play()
                                                                    tween.Completed:Wait()

                                                                    if v21 then
                                                                        if v21.Parent then
                                                                            if v21.Visible then
                                                                                if v2 == n1 then
                                                                                    if v22 then
                                                                                        if v22.IdleEnabled ~= false then
                                                                                            tween2:Play()
                                                                                            tween2.Completed:Wait()

                                                                                            if v21 then
                                                                                                if v21.Parent then
                                                                                                    if v21.Visible then
                                                                                                        if v2 == n1 then
                                                                                                            if v22 then
                                                                                                                if v22.IdleEnabled ~= false then
                                                                                                                    tween3:Play()
                                                                                                                    tween3.Completed:Wait()

                                                                                                                    if v21 then
                                                                                                                        if v21.Parent then
                                                                                                                            if v21.Visible then
                                                                                                                                if v2 == n1 then
                                                                                                                                    if v22 then
                                                                                                                                        if v22.IdleEnabled ~= false then
                                                                                                                                            task.wait(0.6000000000000001)

                                                                                                                                            if v2 == n1 then
                                                                                                                                                continue
                                                                                                                                            end
                                                                                                                                            break
                                                                                                                                        end
                                                                                                                                        break
                                                                                                                                    end

                                                                                                                                    task.wait(0.6000000000000001)

                                                                                                                                    if v2 == n1 then
                                                                                                                                        continue
                                                                                                                                    end
                                                                                                                                    break
                                                                                                                                end
                                                                                                                                break
                                                                                                                            end
                                                                                                                            break
                                                                                                                        end
                                                                                                                        break
                                                                                                                    end
                                                                                                                    break
                                                                                                                end
                                                                                                                break
                                                                                                            end

                                                                                                            tween3:Play()
                                                                                                            tween3.Completed:Wait()

                                                                                                            if v21 then
                                                                                                                if v21.Parent then
                                                                                                                    if v21.Visible then
                                                                                                                        if v2 == n1 then
                                                                                                                            if v22 then
                                                                                                                                if v22.IdleEnabled ~= false then
                                                                                                                                    task.wait(0.6000000000000001)

                                                                                                                                    if v2 == n1 then
                                                                                                                                        continue
                                                                                                                                    end
                                                                                                                                    break
                                                                                                                                end
                                                                                                                                break
                                                                                                                            end

                                                                                                                            task.wait(0.6000000000000001)

                                                                                                                            if v2 == n1 then
                                                                                                                                continue
                                                                                                                            end
                                                                                                                            break
                                                                                                                        end
                                                                                                                        break
                                                                                                                    end
                                                                                                                    break
                                                                                                                end
                                                                                                                break
                                                                                                            end
                                                                                                            break
                                                                                                        end
                                                                                                        break
                                                                                                    end
                                                                                                    break
                                                                                                end
                                                                                                break
                                                                                            end
                                                                                            break
                                                                                        end
                                                                                        break
                                                                                    end

                                                                                    tween2:Play()
                                                                                    tween2.Completed:Wait()

                                                                                    if v21 then
                                                                                        if v21.Parent then
                                                                                            if v21.Visible then
                                                                                                if v2 == n1 then
                                                                                                    if v22 then
                                                                                                        if v22.IdleEnabled ~= false then
                                                                                                            tween3:Play()
                                                                                                            tween3.Completed:Wait()

                                                                                                            if v21 then
                                                                                                                if v21.Parent then
                                                                                                                    if v21.Visible then
                                                                                                                        if v2 == n1 then
                                                                                                                            if v22 then
                                                                                                                                if v22.IdleEnabled ~= false then
                                                                                                                                    task.wait(0.6000000000000001)

                                                                                                                                    if v2 == n1 then
                                                                                                                                        continue
                                                                                                                                    end
                                                                                                                                    break
                                                                                                                                end
                                                                                                                                break
                                                                                                                            end

                                                                                                                            task.wait(0.6000000000000001)

                                                                                                                            if v2 == n1 then
                                                                                                                                continue
                                                                                                                            end
                                                                                                                            break
                                                                                                                        end
                                                                                                                        break
                                                                                                                    end
                                                                                                                    break
                                                                                                                end
                                                                                                                break
                                                                                                            end
                                                                                                            break
                                                                                                        end
                                                                                                        break
                                                                                                    end

                                                                                                    tween3:Play()
                                                                                                    tween3.Completed:Wait()

                                                                                                    if v21 then
                                                                                                        if v21.Parent then
                                                                                                            if v21.Visible then
                                                                                                                if v2 == n1 then
                                                                                                                    if v22 then
                                                                                                                        if v22.IdleEnabled ~= false then
                                                                                                                            task.wait(0.6000000000000001)

                                                                                                                            if v2 == n1 then
                                                                                                                                continue
                                                                                                                            end
                                                                                                                            break
                                                                                                                        end
                                                                                                                        break
                                                                                                                    end

                                                                                                                    task.wait(0.6000000000000001)

                                                                                                                    if v2 == n1 then
                                                                                                                        continue
                                                                                                                    end
                                                                                                                    break
                                                                                                                end
                                                                                                                break
                                                                                                            end
                                                                                                            break
                                                                                                        end
                                                                                                        break
                                                                                                    end
                                                                                                    break
                                                                                                end
                                                                                                break
                                                                                            end
                                                                                            break
                                                                                        end
                                                                                        break
                                                                                    end
                                                                                    break
                                                                                end
                                                                                break
                                                                            end
                                                                            break
                                                                        end
                                                                        break
                                                                    end
                                                                    break
                                                                end
                                                                break
                                                            end

                                                            local position = Position + UDim2.new(0, 0, -0.05, 0)
                                                            local v3 = Position + UDim2.new(0, 0, 0.02, 0)
                                                            local tween = TweenService:Create(
                                                                v21,
                                                                TweenInfo.new(
                                                                    0.15,
                                                                    Enum.EasingStyle.Quad,
                                                                    Enum.EasingDirection.Out
                                                                ),
                                                                {
                                                                    Position = position
                                                                }
                                                            )

                                                            if tween then
                                                                table.insert(t4, tween)
                                                            end

                                                            local tween2 = TweenService:Create(
                                                                v21,
                                                                TweenInfo.new(
                                                                    0.15,
                                                                    Enum.EasingStyle.Quad,
                                                                    Enum.EasingDirection.In
                                                                ),
                                                                {
                                                                    Position = v3
                                                                }
                                                            )

                                                            if tween2 then
                                                                table.insert(t4, tween2)
                                                            end

                                                            local tween3 = TweenService:Create(
                                                                v21,
                                                                TweenInfo.new(
                                                                    0.1,
                                                                    Enum.EasingStyle.Quad,
                                                                    Enum.EasingDirection.Out
                                                                ),
                                                                {
                                                                    Position = Position
                                                                }
                                                            )

                                                            if tween3 then
                                                                table.insert(t4, tween3)
                                                            end

                                                            tween:Play()
                                                            tween.Completed:Wait()

                                                            if v21
                                                                and v21.Parent
                                                                and v21.Visible
                                                                and v2 == n1
                                                                and (not v22 or v22.IdleEnabled ~= false) then
                                                                tween2:Play()
                                                                tween2.Completed:Wait()

                                                                if v21
                                                                    and v21.Parent
                                                                    and v21.Visible
                                                                    and v2 == n1
                                                                    and (not v22 or v22.IdleEnabled ~= false) then
                                                                    tween3:Play()
                                                                    tween3.Completed:Wait()

                                                                    if v21
                                                                        and v21.Parent
                                                                        and v21.Visible
                                                                        and v2 == n1
                                                                        and (not v22 or v22.IdleEnabled ~= false) then
                                                                        task.wait(0.6000000000000001)

                                                                        if v2 ~= n1 then
                                                                            break
                                                                        end
                                                                    else
                                                                        break
                                                                    end
                                                                else
                                                                    break
                                                                end
                                                            else
                                                                break
                                                            end
                                                        else
                                                            break
                                                        end
                                                    else
                                                        break
                                                    end
                                                end
                                            end)
                                        end
                                    end

                                    if Value and Value.Parent then
                                        local v23 = Value
                                        local v24 = button

                                        if v23 then
                                            task.spawn(function()
                                                if not v23 or not v23.Parent then
                                                    return
                                                end

                                                local Position = v23.Position
                                                local udim2 = UDim2.new(0, 0, 0, 4)
                                                local v4 = n1
                                                local tweenInfo = TweenInfo.new(
                                                    0.5,
                                                    Enum.EasingStyle.Quad,
                                                    Enum.EasingDirection.Out
                                                )
                                                local tweenInfo2 = TweenInfo.new(
                                                    0.5,
                                                    Enum.EasingStyle.Quad,
                                                    Enum.EasingDirection.In
                                                )

                                                for _ = 1, 20 do
                                                    if v23 and v23.Parent and v23.Visible and v4 == n1 then
                                                        if v24 then
                                                            if v24.IdleEnabled ~= false then
                                                                local tween = TweenService:Create(v23, tweenInfo, {
                                                                    Position = Position + udim2
                                                                })

                                                                if tween then
                                                                    table.insert(t4, tween)
                                                                end

                                                                tween:Play()
                                                                tween.Completed:Wait()
                                                                task.wait(1)

                                                                if v23 then
                                                                    if v23.Parent then
                                                                        if v23.Visible then
                                                                            if v4 == n1 then
                                                                                if v24 then
                                                                                    if v24.IdleEnabled ~= false then
                                                                                        local tween2 = TweenService:Create(v23, tweenInfo2, {
                                                                                            Position = Position
                                                                                        })

                                                                                        if tween2 then
                                                                                            table.insert(t4, tween2)
                                                                                        end

                                                                                        tween2:Play()
                                                                                        tween2.Completed:Wait()

                                                                                        if v23 then
                                                                                            if v23.Parent then
                                                                                                if v23.Visible then
                                                                                                    if v4 ~= n1 then
                                                                                                        break
                                                                                                    end

                                                                                                    if v24 then
                                                                                                        if v24.IdleEnabled == false then
                                                                                                            break
                                                                                                        end
                                                                                                    end
                                                                                                else
                                                                                                    break
                                                                                                end
                                                                                            else
                                                                                                break
                                                                                            end
                                                                                        else
                                                                                            break
                                                                                        end
                                                                                    else
                                                                                        break
                                                                                    end
                                                                                else
                                                                                    local tween2 = TweenService:Create(v23, tweenInfo2, {
                                                                                        Position = Position
                                                                                    })

                                                                                    if tween2 then
                                                                                        table.insert(t4, tween2)
                                                                                    end

                                                                                    tween2:Play()
                                                                                    tween2.Completed:Wait()

                                                                                    if v23 then
                                                                                        if v23.Parent then
                                                                                            if v23.Visible then
                                                                                                if v4 ~= n1 then
                                                                                                    break
                                                                                                end

                                                                                                if v24 then
                                                                                                    if v24.IdleEnabled == false then
                                                                                                        break
                                                                                                    end
                                                                                                end
                                                                                            else
                                                                                                break
                                                                                            end
                                                                                        else
                                                                                            break
                                                                                        end
                                                                                    else
                                                                                        break
                                                                                    end
                                                                                end
                                                                            else
                                                                                break
                                                                            end
                                                                        else
                                                                            break
                                                                        end
                                                                    else
                                                                        break
                                                                    end
                                                                else
                                                                    break
                                                                end
                                                            else
                                                                break
                                                            end
                                                        else
                                                            local tween = TweenService:Create(v23, tweenInfo, {
                                                                Position = Position + udim2
                                                            })

                                                            if tween then
                                                                table.insert(t4, tween)
                                                            end

                                                            tween:Play()
                                                            tween.Completed:Wait()
                                                            task.wait(1)

                                                            if v23 and v23.Parent and v23.Visible and v4 == n1 then
                                                                if v24 then
                                                                    if v24.IdleEnabled ~= false then
                                                                        local tween2 = TweenService:Create(v23, tweenInfo2, {
                                                                            Position = Position
                                                                        })

                                                                        if tween2 then
                                                                            table.insert(t4, tween2)
                                                                        end

                                                                        tween2:Play()
                                                                        tween2.Completed:Wait()

                                                                        if v23 then
                                                                            if v23.Parent then
                                                                                if v23.Visible then
                                                                                    if v4 ~= n1 then
                                                                                        break
                                                                                    end

                                                                                    if v24 then
                                                                                        if v24.IdleEnabled == false then
                                                                                            break
                                                                                        end
                                                                                    end
                                                                                else
                                                                                    break
                                                                                end
                                                                            else
                                                                                break
                                                                            end
                                                                        else
                                                                            break
                                                                        end
                                                                    else
                                                                        break
                                                                    end
                                                                else
                                                                    local tween2 = TweenService:Create(v23, tweenInfo2, {
                                                                        Position = Position
                                                                    })

                                                                    if tween2 then
                                                                        table.insert(t4, tween2)
                                                                    end

                                                                    tween2:Play()
                                                                    tween2.Completed:Wait()

                                                                    if not (v23 and v23.Parent and v23.Visible)
                                                                        or v4 ~= n1
                                                                        or v24 and v24.IdleEnabled == false then
                                                                        break
                                                                    end
                                                                end
                                                            else
                                                                break
                                                            end
                                                        end
                                                    else
                                                        break
                                                    end
                                                end
                                            end)
                                        end
                                    end

                                    AdDebugPrint(("%s SHOW completed; final Position=%s AbsPos=%s"):format(
                                        Name,
                                        tostring(Value.Position),
                                        (tostring(Value.AbsolutePosition))
                                    ))
                                end
                            end)
                            tween2:Play()

                            local v20 = GetCurrentRegionTag and GetCurrentRegionTag() or nil

                            if v20 then
                                Telemetry.send("PromptRegion_" .. v20)
                            end
                        end
                    end)
                else
                    warn("MoveOnSignal on", instance:GetFullName(), "missing or invalid StringReq attribute")
                end
            else
                warn("MoveOnSignal on", instance:GetFullName(), "missing or invalid BindableEvent value")
            end
        end

        if Value then
            local Close = Value:FindFirstChild("Close", true)

            if Close and Close:IsA("GuiButton") then
                Close.MouseButton1Click:Connect(function()
                    AdDebugPrint("Close button clicked for", Name)
                    button.IdleEnabled = false
                    button.IsActive = false

                    local Button = button.Button

                    if Button and Button.Parent then
                        if Button.Visible ~= false then
                            AdDebugPrint("applyVisibilityToButton for", Button:GetFullName(), "shouldShow=", false)
                        end

                        Button.Visible = false

                        local MoveFrame = button.MoveFrame
                        local OriginalPos = button.OriginalPos
                        local TargetPos = button.TargetPos
                        local MoveTime = button.MoveTime

                        CancelAllIdleTweens()

                        if MoveFrame and OriginalPos and TargetPos and button.IsShown then
                            button.IsShown = false
                            button.IdleEnabled = false
                            button.IsActive = false
                            tweenGuiPosition(MoveFrame, OriginalPos, MoveTime)
                        end
                    end

                    if AdRewardsController and AdRewardsController.TriggerPromptInteracted then
                        AdRewardsController.TriggerPromptInteracted()
                    end
                end)
            end
        end

        table.insert(t1[str].buttons, button)

        local Button = button.Button

        if Button and Button.Parent then
            if Button.Visible ~= false then
                AdDebugPrint("applyVisibilityToButton for", Button:GetFullName(), "shouldShow=", false)
            end

            Button.Visible = false

            local MoveFrame2 = button.MoveFrame
            local OriginalPos = button.OriginalPos
            local TargetPos = button.TargetPos
            local MoveTime2 = button.MoveTime

            CancelAllIdleTweens()

            if MoveFrame2 and OriginalPos and TargetPos and button.IsShown then
                button.IsShown = false
                button.IdleEnabled = false
                button.IsActive = false
                tweenGuiPosition(MoveFrame2, OriginalPos, MoveTime2)
            end
        end

        refreshPlacementStatus(str, false)
        Parent.MouseButton1Down:Connect(function()
            AdDebugPrint("Placement button clicked:", Name, "placementKey=", str)
            task.delay(0.1, function()
                if not Parent or not Parent.Parent or not Parent.Visible then
                    return
                end

                button.IdleEnabled = false
                button.IsActive = false

                local Button = button.Button

                if Button and Button.Parent then
                    if Button.Visible ~= false then
                        AdDebugPrint("applyVisibilityToButton for", Button:GetFullName(), "shouldShow=", false)
                    end

                    Button.Visible = false

                    local MoveFrame = button.MoveFrame
                    local OriginalPos = button.OriginalPos
                    local TargetPos = button.TargetPos
                    local MoveTime = button.MoveTime

                    CancelAllIdleTweens()

                    if MoveFrame and OriginalPos and TargetPos and button.IsShown then
                        button.IsShown = false
                        button.IdleEnabled = false
                        button.IsActive = false
                        tweenGuiPosition(MoveFrame, OriginalPos, MoveTime)
                    end
                end

                if AdRewardsController and AdRewardsController.TriggerPromptInteracted then
                    AdRewardsController.TriggerPromptInteracted()
                end
            end)

            local AdState, v26, v27

            if not GetAdState then
                warn("WatchAdButtonController: GetAdState not set")
                AdState = false
                v26 = false
                v27 = false
            else
                AdState, v26, v27 = GetAdState()
            end

            AdDebugPrint("Availability on click:", "adEligible=", AdState, "adReady=", v26, "inAd=", v27)

            if not AdState then
                warn("Player not eligible for ads (placement button)")

                return
            end

            if not v26 then
                warn("Ad not ready yet (placement button)")

                return
            end

            if v27 then
                return
            end

            if not PlayAd then
                warn("PlayAd callback not set")

                return
            end

            CancelAllIdleTweens()

            local regionTag = GetCurrentRegionTag and GetCurrentRegionTag() or nil

            v1 = {
                placementKey = str,
                config = t1[str].Config,
                regionTag = regionTag
            }

            local Button = button.Button

            if Button and Button.Parent then
                if Button.Visible ~= false then
                    AdDebugPrint("applyVisibilityToButton for", Button:GetFullName(), "shouldShow=", false)
                end

                Button.Visible = false

                local MoveFrame = button.MoveFrame
                local OriginalPos = button.OriginalPos
                local TargetPos = button.TargetPos
                local MoveTime = button.MoveTime

                CancelAllIdleTweens()

                if MoveFrame and OriginalPos and TargetPos and button.IsShown then
                    button.IsShown = false
                    button.IdleEnabled = false
                    button.IsActive = false
                    tweenGuiPosition(MoveFrame, OriginalPos, MoveTime)
                end
            end

            local PromptName = t1[str].Config.PromptName or str

            Telemetry.send("StartAd_" .. PromptName)

            if regionTag then
                Telemetry.send("StartAdRegion_" .. regionTag)
            end

            local v25 = PlayAd(AdPlacementID)

            AdDebugPrint("PlayAd returned", v25)

            if v25 and AdRewardsController and AdRewardsController.TriggerPromptInteracted then
                AdRewardsController.TriggerPromptInteracted()
            end
        end)
    else
        warn("WatchAdToClaim parent is not a GuiButton:", instance:GetFullName())
    end
end

local function findclaimbuttons()
    table.clear(descendants)
    t1 = {}
    t2 = {}
    t3 = {}

    if not PlayerGui then
        warn("WatchAdButtonController: PlayerGui nil in findclaimbuttons")

        return
    end

    local Descendants = PlayerGui:GetDescendants()

    for _, descendant in pairs(Descendants) do
        if descendant.Name == "WatchAdToClaim" and descendant:IsA("Configuration") then
            table.insert(descendants, descendant)
        end
    end

    AdDebugPrint("Found", #descendants, "WatchAdToClaim configs")

    for _, instance in pairs(descendants) do
        connectclaimbutton(instance)
    end

    for placementKey, _ in pairs(t1) do
        evaluatePlacementVisibility(placementKey)
    end
end

function WatchAdButtonController.Init(player: table)
    PlayerGui = player.PlayerGui
    PlayAd = player.PlayAd
    GetAdState = player.GetAdState
    GetCurrentRegionTag = player.GetCurrentRegionTag

    local ok, result = pcall(function()
        findclaimbuttons()
    end)

    if not ok then
        warn("WatchAdButtonController: findclaimbuttons failed:", result)
    end
end

function WatchAdButtonController.EvaluateAllPlacementButtons()
    for placementKey, _ in pairs(t1) do
        evaluatePlacementVisibility(placementKey)
    end
end

function WatchAdButtonController.OnAdCompleted(p11: boolean, showAdResult)
    local v28 = v1

    v1 = nil

    if not v28 then
        AdDebugPrint("OnAdCompleted with no CurrentPlacementContext; ignoring")

        return
    end

    local placementKey = v28.placementKey
    local config = v28.config
    local regionTag = v28.regionTag

    if not placementKey or not config then
        AdDebugPrint("OnAdCompleted missing placementKey or cfg; ignoring")

        return
    end

    local PromptName = config.PromptName or placementKey
    local ClaimString = config.ClaimString or "UnknownReward"
    local lastClaimAt = os.time()
    local t6 = t2[placementKey]

    if not t6 then
        t6 = {
            claimCount = 0,
            firstClaimAt = nil,
            lastClaimAt = nil,
            serverUsed = nil,
            serverLimit = nil
        }
    else
        t6.claimCount = t6.claimCount or 0
    end

    if p11 and showAdResult == Enum.ShowAdResult.ShowCompleted then
        t6.claimCount += 1
        t6.firstClaimAt = t6.firstClaimAt or lastClaimAt
        t6.lastClaimAt = lastClaimAt
        t2[placementKey] = t6
        AdDebugPrint("OnAdCompleted success for", placementKey, "claimCount=", t6.claimCount)
        task.spawn(function()
            refreshPlacementStatus(placementKey, true)
        end)
        Telemetry.send("AdWatchComplete_" .. PromptName)

        if regionTag then
            Telemetry.send("AdWatchComplete_" .. regionTag)
            Telemetry.send("RewardGrant_" .. ClaimString .. "_" .. regionTag)
        else
            Telemetry.send("RewardGrant_" .. ClaimString)
        end

        evaluatePlacementVisibility(placementKey)

        local duration = tonumber(config.Cooldown) or 0

        if duration > 0 then
            task.delay(duration, function()
                evaluatePlacementVisibility(placementKey)
            end)
        end
    else
        AdDebugPrint("OnAdCompleted incomplete / failed for", placementKey, "isSuccess=", p11, "result=", showAdResult)
        Telemetry.send("AdWatchIncomplete_" .. PromptName)

        if regionTag then
            Telemetry.send("AdWatchIncomplete_" .. regionTag)
        end
    end
end

return WatchAdButtonController
