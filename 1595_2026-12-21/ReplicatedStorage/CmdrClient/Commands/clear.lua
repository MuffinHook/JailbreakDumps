local Players = game:GetService("Players")

return {
    Name = "clear",
    Description = "Clear all lines above the entry line of the console window.",
    Group = "Help",
    Aliases = {},
    Args = {},
    ClientRun = function()
        local Value = Players.LocalPlayer:WaitForChild("CmdrFrameValue").Value

        if Value then
            for _, child in pairs(Value:GetChildren()) do
                if child.Name == "Line" and (child:IsA("TextLabel") or child:IsA("TextBox")) then
                    child:Destroy()
                end
            end
        end

        return ""
    end
}
