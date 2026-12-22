local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Binder = require(ReplicatedStorage.Std.Binder)
local ContextTutorialSystem = {}

function ContextTutorialSystem.init()
    local binders = {}

    for _, child in ipairs(script.Parent.Module:GetChildren()) do
        local Class = child.Class
        local binder = Binder.new(child.Name, require(Class))

        binder:Start()
        table.insert(binders, binder)
    end
end

return ContextTutorialSystem
