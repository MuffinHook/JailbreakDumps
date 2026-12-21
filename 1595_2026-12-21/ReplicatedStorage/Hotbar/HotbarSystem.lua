local HotbarItemRes = require(script.Parent.HotbarItemRes)
local HotbarSystem = {}

function HotbarSystem.init()
    require(script.Parent.HotbarItemSystem).init()
end

function HotbarSystem.setColor(color)
    local gui = HotbarItemRes.gui

    for _, child in ipairs(gui.Container:GetChildren()) do
        if child:IsA(HotbarItemRes.presetFrame.ClassName) then
            child.Button.UIStroke.Color = color
            child.Button.Index.TextColor3 = color
        end
    end
end

function HotbarSystem.show()
    local gui = HotbarItemRes.gui

    if gui then
        gui.Enabled = true
    end
end

function HotbarSystem.hide()
    local gui = HotbarItemRes.gui

    if gui then
        gui.Enabled = false
    end
end

function HotbarSystem.pushHide()
    local gui = HotbarItemRes.gui
    local v1 = gui ~= nil and gui.Enabled

    if gui then
        gui.Enabled = false
    end

    local v2 = false

    return function()
        if v2 then
            return
        end

        v2 = true

        if v1 and gui then
            gui.Enabled = true
        end
    end
end

return HotbarSystem
