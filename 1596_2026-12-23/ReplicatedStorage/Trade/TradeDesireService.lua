local CaptureService = game:GetService("CaptureService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local TradeDesireConsts = require(ReplicatedStorage.Trade.TradeDesireConsts)
local RunService = game:GetService("RunService")
local TradeConsts = require(ReplicatedStorage.Trade.TradeConsts)
local TradeDesireService = {}

function TradeDesireService.init()
    local function onCharacterAdded(character)
        local Player = Players:GetPlayerFromCharacter(character)
        local Head = character:WaitForChild("Head", 3)
        local maid = Maid.new()
        local clone = ReplicatedStorage.Trade.Res.TradeDesireGui:Clone()

        clone.Parent = Players.LocalPlayer.PlayerGui
        clone.Adornee = Head
        clone.Enabled = true
        maid:GiveTask(clone)

        local maid2 = Maid.new()

        maid:GiveTask(maid2)

        local function updateDesireText()
            maid2:DoCleaning()

            local TradeDesireText = character:GetAttribute("TradeDesireText")

            clone.Bar.Visible = TradeDesireText ~= nil
            clone.Blank.Visible = TradeDesireText == nil and Player == Players.LocalPlayer

            if TradeDesireText then
                clone.Bar.TextLabel.Text = TradeDesireText

                if Player:GetAttribute(TradeConsts.TRADING_VIP_ATTRIBUTE_NAME) then
                    maid2:GiveTask(RunService.Heartbeat:Connect(function()
                        local h = os.clock() % TradeDesireConsts.RAINBOW_ANIMATION_CYCLE_TIME / TradeDesireConsts.RAINBOW_ANIMATION_CYCLE_TIME

                        clone.Bar.TextLabel.TextColor3 = Color3.fromHSV(h, 1, 1)
                    end))
                end
            end
        end

        updateDesireText()
        maid:GiveTask(character:GetAttributeChangedSignal("TradeDesireText"):Connect(updateDesireText))

        if Player == Players.LocalPlayer then
            local clone2 = ReplicatedStorage.Trade.Res.TradeDesireEditGui:Clone()

            clone2.Parent = Players.LocalPlayer.PlayerGui
            clone2.Enabled = false
            maid:GiveTask(clone2)

            local TextBox = clone2.Bar.TextBox

            maid:GiveTask(TextBox:GetPropertyChangedSignal("Text"):Connect(function()
                local Text = TextBox.Text

                if #Text > TradeDesireConsts.MAX_TEXT_LENGTH then
                    Text = Text:sub(1, TradeDesireConsts.MAX_TEXT_LENGTH)
                end

                TextBox.Text = Text
            end))

            local function attemptSetDesire()
                local Text = TextBox.Text

                clone2.Enabled = false
                ReplicatedStorage:FindFirstChild("SetTradeDesireRemote"):FireServer(Text)
            end

            maid:GiveTask(clone2.Bar.Submit.MouseButton1Down:Connect(attemptSetDesire))
            maid:GiveTask(clone2.Bar.TextBox.FocusLost:Connect(function(enterPressed)
                if enterPressed then
                    local Text = TextBox.Text

                    clone2.Enabled = false
                    ReplicatedStorage:FindFirstChild("SetTradeDesireRemote"):FireServer(Text)
                end
            end))

            local function toggleDesireEdit()
                clone2.Enabled = not clone2.Enabled

                if clone2.Enabled then
                    clone2.Bar.TextBox:CaptureFocus()
                end
            end

            maid:GiveTask(clone.Bar.MouseButton1Down:Connect(toggleDesireEdit))
            maid:GiveTask(clone.Blank.MouseButton1Down:Connect(toggleDesireEdit))
        end

        maid:GiveTask(Head.AncestryChanged:Connect(function(_, parent)
            if not parent then
                maid:DoCleaning()
            end
        end))
    end

    local function onPlayerAdded(player)
        if player.Character then
            task.spawn(onCharacterAdded, player.Character)
        end

        player.CharacterAdded:Connect(onCharacterAdded)
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character then
            task.spawn(onCharacterAdded, player.Character)
        end

        player.CharacterAdded:Connect(onCharacterAdded)
    end

    Players.PlayerAdded:Connect(onPlayerAdded)
    CaptureService.CaptureBegan:Connect(function(captureType)
        if captureType == Enum.CaptureType.Screenshot then
            for _, billboardGui in Players.LocalPlayer.PlayerGui:QueryDescendants("BillboardGui#TradeDesireGui") do
                billboardGui.PlayerToHideFrom = Players.LocalPlayer
            end
        end
    end)
    CaptureService.CaptureEnded:Connect(function(captureType)
        if captureType == Enum.CaptureType.Screenshot then
            for _, billboardGui in Players.LocalPlayer.PlayerGui:QueryDescendants("BillboardGui#TradeDesireGui") do
                billboardGui.PlayerToHideFrom = nil
            end
        end
    end)
end

return TradeDesireService
