local GamepadImage = {}
local t1 = {}

for _, child in pairs(script.Spritesheets:GetChildren()) do
    t1[child.Name] = {}

    for _, child2 in pairs(child:GetChildren()) do
        t1[child.Name][child2.Name] = require(child2).new()
    end
end

local function getImageInstance(p1, p2, p3)
    if type(p2) == "userdata" then
        p2 = string.sub(tostring(p2), 14)
    end

    local v1 = t1.XboxOne[p3]

    if not v1 then
        warn("Could not find style: " .. p3)

        return
    end

    return v1:GetSprite(p1, p2)
end

function GamepadImage.GetImageLabel(_, p5, p6, p7)
    return getImageInstance("ImageLabel", p5, p6, p7)
end

function GamepadImage.GetImageButton(_, p9, p10, p11)
    return getImageInstance("ImageButton", p9, p10, p11)
end

return GamepadImage
