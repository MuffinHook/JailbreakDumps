local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Binder = require(ReplicatedStorage.Std.Binder)
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local GameModeConsts = require(ReplicatedStorage.GameMode.GameModeConsts)
local Confirmation = require(ReplicatedStorage.Module.Confirmation)
local GameModeService = {}

function GameModeService.init(p1)
    local em = p1.em

    Binder.new("GameMode", function(p2)
        local maid = Maid.new()
        local Name = p2.Name
        local child = script.Parent.Mode:FindFirstChild(Name)

        assert(child ~= nil, "No Client ModuleScript found for game mode " .. Name)
        require(child).launch(maid, p2)

        return maid
    end):Start()

    local gameModeWinnerRemote = ReplicatedStorage:FindFirstChild(GameModeConsts.GAME_MODE_WINNER_REMOTE_NAME)

    if gameModeWinnerRemote then
        gameModeWinnerRemote.OnClientEvent:Connect(function(p3, p4)
            if p3 == "BattleRoyale" or p3 == "TankRoyale" then
                local clone = ReplicatedStorage.GameMode.Res:FindFirstChild("BRGui"):Clone()

                clone.Parent = Players.LocalPlayer.PlayerGui
                clone.Enabled = true
                clone.Winner.Player.Text = string.upper(p4 or "Player")

                if p3 == "BattleRoyale" then
                    clone.Winner.Title.Text = "JAILBREAK: BATTLE ROYALE"
                elseif p3 == "TankRoyale" then
                    clone.Winner.Title.Text = "JAILBREAK: TANK ROYALE"
                    clone.Winner.ImageLabel.ImageColor3 = Color3.fromRGB(78, 189, 72)
                    clone.Winner.Player.TextColor3 = Color3.fromRGB(0, 255, 51)
                    clone.Winner.Title.TextColor3 = Color3.fromRGB(0, 255, 51)
                end

                clone.Winner.Visible = true
                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 2820822548)
                em.o31f829u(5)
                task.wait(6)
                clone:Destroy()
            end
        end)
    end

    function em.zsmfkigu(p5, duration, remote)
        local confirmation = Confirmation.new(p5)

        confirmation.Maid:GiveTask(confirmation.OnYes:Connect(function()
            print("YES")

            if remote then
                remote:FireServer()
            end
        end))
        confirmation.Maid:GiveTask(function()
            print("no close!")
        end)
        task.delay(duration, function()
            confirmation:Destroy()
        end)
    end
end

return GameModeService
