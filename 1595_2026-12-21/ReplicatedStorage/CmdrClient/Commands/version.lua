return {
    Name = "version",
    Description = "Shows the current version of Cmdr",
    Group = "DefaultDebug",
    Args = {},
    ClientRun = function()
        return ("Cmdr Version %s"):format("v1.12.0")
    end
}
