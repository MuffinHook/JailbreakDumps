local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
    Name = "op",
    Description = "Give player operator (admin) privileges!",
    Group = "VipOwner",
    AutoExec = { "alias \"listOps|List players with OP.\" op" },
    Args = {
        {
            Type = "players",
            Name = "ops",
            Description = "The player(s) to make op. Leave blank to view current op list.",
            Optional = true
        }
    },
    ClientRun = function(context, p1)
        if not p1 then
            context:Reply("Loading current players with OP...")

            local OpList = ReplicatedStorage:FindFirstChild("OpList")

            if OpList then
                for _, child in OpList:GetChildren() do
                    local str = tostring(child.Name)
                    local Player = Players:GetPlayerByUserId((tonumber(child.Name)))

                    if Player then
                        str = Player.Name
                    else
                        pcall(function()
                            str = Players:GetNameFromUserIdAsync((tonumber(child.Name)))
                        end)
                    end

                    context:Reply(str)
                end
            end

            return "Done"
        end
    end
}
