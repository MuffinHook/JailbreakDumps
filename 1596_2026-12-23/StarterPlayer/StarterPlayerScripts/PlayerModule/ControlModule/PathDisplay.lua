local PathDisplay = {}

PathDisplay.spacing = 8
PathDisplay.image = "rbxasset://textures/Cursors/Gamepad/Pointer.png"
PathDisplay.imageSize = Vector2.new(2, 2)

local t1 = {}
local t2 = {}
local Model = Instance.new("Model")

Model.Name = "PathDisplayPoints"

local Part = Instance.new("Part")

Part.Anchored = true
Part.CanCollide = false
Part.Transparency = 1
Part.Name = "PathDisplayAdornee"
Part.CFrame = CFrame.new(0, 0, 0)
Part.Parent = Model

local t3 = {}
local n1 = 30

for i = 1, n1 do
    local ImageHandleAdornment = Instance.new("ImageHandleAdornment")

    ImageHandleAdornment.Archivable = false
    ImageHandleAdornment.Adornee = Part
    ImageHandleAdornment.Image = PathDisplay.image
    ImageHandleAdornment.Size = PathDisplay.imageSize
    t3[i] = ImageHandleAdornment
end

local function retrieveFromPool()
    local v1 = t3[1]

    if not v1 then
        return nil
    end

    t3[1] = t3[n1]
    t3[n1] = nil
    n1 -= 1

    return v1
end

local function returnToPool(p1)
    n1 += 1
    t3[n1] = p1
end

local function renderPoint(p2: vector, _)
    if n1 == 0 then
        return nil
    end

    local hit, position, normal = workspace:FindPartOnRayWithIgnoreList(Ray.new(
        p2 + Vector3.new(0, 2, 0),
        Vector3.new(0, -8, 0)
    ), { game.Players.LocalPlayer.Character, workspace.CurrentCamera })

    if not hit then
        return nil
    end

    local cframe = CFrame.new(position, position + normal)
    local v2 = t3[1]
    local v3

    if not v2 then
        v3 = nil
    else
        t3[1] = t3[n1]
        t3[n1] = nil
        n1 -= 1
        v3 = v2
    end

    v3.CFrame = cframe
    v3.Parent = Model

    return v3
end

function PathDisplay.setCurrentPoints(currentPoints)
    if typeof(currentPoints) == "table" then
        t1 = currentPoints
    else
        t1 = {}
    end
end

function PathDisplay.clearRenderedPath()
    for _, value in ipairs(t2) do
        value.Parent = nil
        n1 += 1
        t3[n1] = value
    end

    t2 = {}
    Model.Parent = nil
end

function PathDisplay.renderPath()
    PathDisplay.clearRenderedPath()

    if not t1 or #t1 == 0 then
        return
    end

    local v4 = #t1
    local v5 = t1[v4]
    local n2 = 0

    t2[1] = renderPoint(v5, true)

    if not t2[1] then
        return
    end

    while true do
        local v6 = t1[v4]
        local v7 = t1[v4 - 1]

        if v4 < 2 then
            break
        end

        local v8 = v7 - v6
        local magnitude = v8.magnitude

        if magnitude < n2 then
            n2 -= magnitude
            v4 -= 1
        else
            local v9 = v6 + v8.unit * n2
            local v10 = renderPoint(v9, false)

            if v10 then
                t2[#t2 + 1] = v10
            end

            n2 += PathDisplay.spacing
        end
    end

    Model.Parent = workspace.CurrentCamera
end

return PathDisplay
