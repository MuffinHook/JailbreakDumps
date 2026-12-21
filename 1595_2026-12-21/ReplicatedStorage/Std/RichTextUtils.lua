local RichTextUtils = {}

function RichTextUtils.addColorToText(text, textColor3)
    assert(typeof(text) == "string", "text must be a string")
    assert(typeof(textColor3) == "Color3", "textColor3 must be a Color3")
    assert(textColor3.R >= 0 and textColor3.R <= 1, "textColor3.R must be between 0 and 1")
    assert(textColor3.G >= 0 and textColor3.G <= 1, "textColor3.G must be between 0 and 1")
    assert(textColor3.B >= 0 and textColor3.B <= 1, "textColor3.B must be between 0 and 1")

    return "<font color='#" .. textColor3:ToHex() .. "'>" .. text .. "</font>"
end

function RichTextUtils.addStrokeToText(text: string, strokeColor3: Color3, p1: number)
    assert(typeof(text) == "string", "text must be a string")
    assert(typeof(strokeColor3) == "Color3", "strokeColor3 must be a Color3")
    p1 = p1 or 1

    return "<stroke color='#" .. strokeColor3:ToHex() .. "' thickness='" .. tostring(p1) .. "' join='meter'>" .. text .. "</stroke>"
end

function RichTextUtils.doesTextHaveColor(text: string)
    assert(typeof(text) == "string", "text must be a string")

    return string.find(text, "<font color='#") ~= nil
end

function RichTextUtils.extractColorFromText(text: string)
    assert(typeof(text) == "string", "text must be a string")

    local v1 = string.find(text, "<font color='#")

    if not v1 then
        return nil
    end

    v1 += 14

    local v2 = v1 + 6 - 1
    local v3 = string.sub(text, v1, v2)

    return (Color3.fromHex(v3))
end

return RichTextUtils
