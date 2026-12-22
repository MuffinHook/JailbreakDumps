local Players = game:GetService("Players")
local CmdrRadioCommand

return {
    Name = "radio",
    Description = "Inspect radio: info, playlist, tune, track, seek, skip, host, hostnow, sources, scan, reset",
    Group = "DefaultAdmin",
    AutoExec = { "radio" },
    Args = {
        function(...)
            if not CmdrRadioCommand then
                return nil
            end

            return CmdrRadioCommand.Args[1](...)
        end,
        function(...)
            if not CmdrRadioCommand then
                return nil
            end

            return CmdrRadioCommand.Args[2](...)
        end
    },
    ClientRun = function(...)
        if not CmdrRadioCommand then
            task.spawn(function()
                CmdrRadioCommand = require(Players.LocalPlayer.PlayerGui:WaitForChild("CmdrRadioCommand"))
            end)

            return
        end

        return CmdrRadioCommand.ClientRun(...)
    end
}
