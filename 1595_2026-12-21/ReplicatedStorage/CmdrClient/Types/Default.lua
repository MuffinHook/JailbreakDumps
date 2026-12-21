local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CmdrPermission = require(ReplicatedStorage.CmdrExt.CmdrPermission)

return function(p1)
    p1:RegisterHook("BeforeRun", function(p2)
        if CmdrPermission.groupAllowed(p2.Executor, p2.Group) then
            return
        end

        return "You don't have permission to run this command"
    end)
end
