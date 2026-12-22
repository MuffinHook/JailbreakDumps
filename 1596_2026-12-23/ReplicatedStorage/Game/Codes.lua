game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AlexWM = require(ReplicatedStorage.Module.AlexWM)
local CollectionService = game:GetService("CollectionService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction

return {
    Init = function(p1)
        local CodesGui = ReplicatedStorage.StarterGui:FindFirstChild("CodesGui")

        CodesGui.Parent = LocalPlayer.PlayerGui

        local MainWindowGroup = p1.MainWindowGroup
        local Event = p1.Event

        local function WindowOpen()
            CodesGui.Enabled = true
        end

        local function WindowClose()
            CodesGui.Enabled = false
        end

        local function RemovedFun(atm)
            CircleAction.Remove(atm)

            return true
        end

        local Window = AlexWM.MakeWindow()

        Window.OpenFun = WindowOpen
        Window.CloseFun = WindowClose
        AlexWM.WindowGroupAdd(MainWindowGroup, Window)
        CodesGui.CodeContainer.Close.MouseButton1Down:Connect(function()
            AlexWM.WindowClose(Window)
        end)

        local function preUpdateFun(p2)
            p2.Enabled = not Window.IsOpen
        end

        local function action(p3, p4)
            if p4 then
                AlexWM.WindowOpen(Window)
                p3.Enabled = not Window.IsOpen
            end
        end

        local function AddedFun(part)
            local t1 = {
                Name = "Open ATM",
                Timed = false,
                Dist = 7,
                PreUpdatePeriod = 0.5,
                Part = part,
                Callback = action,
                ValidRoot = part.Parent,
                PreUpdateFun = preUpdateFun
            }

            CircleAction.Add(t1, part)

            return true
        end

        local function Submit()
            local Text = CodesGui.CodeContainer.Background.CodeContainer.Code.Text

            if #Text <= 0 or #Text >= 30 then
                return false
            end

            CodesGui.CodeContainer.Background.CodeContainer.Code.Text = ""
            -- decoded: "cy2c5ny4"
            Event:FireServer(
                "c" .. ("o2ye"):sub(2, 3):reverse() .. "" .. "" .. ("n45m5cu4xm"):sub(5, 6):reverse() .. "" .. "" .. ("gcntlu"):sub(3, 3):reverse():reverse():reverse() .. "" .. "" .. ("m8ytid"):sub(3, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "4",
                Text
            )
            AlexWM.WindowClose(Window)
        end

        CodesGui.CodeContainer.Background.Redeem.MouseButton1Down:Connect(Submit)
        CodesGui.CodeContainer.Background.CodeContainer.Code.FocusLost:Connect(function(enterPressed)
            if enterPressed then
                Submit()
            end
        end)

        for _, atm in next, CollectionService:GetTagged("ATM") do
            local t2 = {
                Name = "Open ATM",
                Timed = false,
                Dist = 7,
                PreUpdatePeriod = 0.5,
                Part = atm,
                Callback = action,
                ValidRoot = atm.Parent,
                PreUpdateFun = preUpdateFun
            }

            CircleAction.Add(t2, atm)
        end

        CollectionService:GetInstanceAddedSignal("ATM"):Connect(AddedFun)
        CollectionService:GetInstanceRemovedSignal("ATM"):Connect(RemovedFun)
    end
}
