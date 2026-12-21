local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
    Name = "exit",
    Description = "Exit the console",
    Group = "Help",
    Args = {},
    ClientRun = function(_, _, _)
        require(ReplicatedStorage.Game.SidebarUI).onDevPanelToggle:Fire()

        return true
    end
}
