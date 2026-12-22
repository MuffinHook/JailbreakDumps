local Players = game:GetService("Players")

return {
    Name = "hover",
    Description = "Returns the name of the player you are hovering over.",
    Group = "DefaultUtil",
    Args = {},
    ClientRun = function()
        local Target = Players.LocalPlayer:GetMouse().Target

        if not Target then
            return ""
        end

        local Player = Players:GetPlayerFromCharacter(Target:FindFirstAncestorOfClass("Model"))

        return Player and Player.Name or ""
    end
}
