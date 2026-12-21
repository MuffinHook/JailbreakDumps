local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local Window = require(script.Parent.CmdrInterface.Window)

return function(p1)
    p1:HandleEvent("Message", function(p2)
        if TextChatService.ChatVersion == Enum.ChatVersion.LegacyChatService then
            StarterGui:SetCore("ChatMakeSystemMessage", {
                Text = ("[Announcement] %s"):format(p2),
                Color = Color3.fromRGB(249, 217, 56)
            })
        else
            TextChatService.TextChannels.RBXSystem:DisplaySystemMessage(`<font color=\"rgb(249, 217, 56)\">[Announcement] {p2}</font>`)
        end
    end)
    p1:HandleEvent("AddLine", function(...)
        Window:AddLine(...)
    end)
end
