game:GetService("TextChatService")
local StarterGui = game:GetService("StarterGui")
local ChatUtils = {}
local enabled = true
local v1 = true

function ChatUtils.setEnabled(enabled2: boolean)
    enabled = enabled2

    if enabled2 == false then
        v1 = StarterGui:GetCore("ChatActive")
        StarterGui:SetCore("ChatActive", false)
    elseif not StarterGui:GetCore("ChatActive") then
        StarterGui:SetCore("ChatActive", v1)
    end
end

function ChatUtils.getEnabled()
    return enabled
end

function ChatUtils.hide()
    ChatUtils.setEnabled(false)

    return function()
        ChatUtils.setEnabled(true)
    end
end

return ChatUtils
