local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ItemDataUtils = {}

function ItemDataUtils.getConfig(name)
    local child = ReplicatedStorage.Game.ItemConfig:FindFirstChild(name)

    if child == nil then
        return nil
    end

    return require(child)
end

return ItemDataUtils
