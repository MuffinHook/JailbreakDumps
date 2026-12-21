local Players = game:GetService("Players")
local CurrentCamera = game.Workspace.CurrentCamera
local min = math.min
local tan = math.tan
local rad = math.rad
local new = Ray.new

local function getTotalTransparency(part)
    return 1 - (1 - part.Transparency) * (1 - part.LocalTransparencyModifier)
end

local function eraseFromEnd(list, p1)
    for i = #list, p1 + 1, -1 do
        list[i] = nil
    end
end

local v1, v5

local function updateProjection()
    local v6 = rad(CurrentCamera.FieldOfView)
    local ViewportSize = CurrentCamera.ViewportSize
    local v7 = ViewportSize.X / ViewportSize.Y

    v5 = tan(v6 / 2) * 2
    v1 = v7 * v5
end

CurrentCamera:GetPropertyChangedSignal("FieldOfView"):Connect(updateProjection)
CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateProjection)

local v2 = rad(CurrentCamera.FieldOfView)
local ViewportSize = CurrentCamera.ViewportSize
local v3 = ViewportSize.X / ViewportSize.Y

v5 = tan(v2 / 2) * 2
v1 = v3 * v5

local NearPlaneZ = CurrentCamera.NearPlaneZ

CurrentCamera:GetPropertyChangedSignal("NearPlaneZ"):Connect(function()
    NearPlaneZ = CurrentCamera.NearPlaneZ
end)

local t1 = {}
local t2 = {}
local blacklistArrays = {}

local function refreshIgnoreList()
    local n1 = 1

    t1 = {}

    for _, value in pairs(t2) do
        t1[n1] = value
        n1 += 1
    end

    for _, value in blacklistArrays do
        for _, value in value do
            t1[n1] = value
            n1 += 1
        end
    end
end

local function playerAdded(player)
    local function characterAdded(character)
        t2[player] = character
        refreshIgnoreList()
    end

    local function characterRemoving()
        t2[player] = nil
        refreshIgnoreList()
    end

    player.CharacterAdded:Connect(characterAdded)
    player.CharacterRemoving:Connect(characterRemoving)

    if player.Character then
        t2[player] = player.Character
        refreshIgnoreList()
    end
end

local function playerRemoving(player)
    t2[player] = nil
    refreshIgnoreList()
end

Players.PlayerAdded:Connect(playerAdded)
Players.PlayerRemoving:Connect(playerRemoving)

for _, player in ipairs(Players:GetPlayers()) do
    playerAdded(player)
end

refreshIgnoreList()

local function addBlacklistArray(blacklistArray)
    table.insert(blacklistArrays, blacklistArray)
    refreshIgnoreList()

    return function()
        local index = table.find(blacklistArrays, blacklistArray)

        if index then
            table.remove(blacklistArrays, index)
            refreshIgnoreList()
        end

        return nil
    end
end

local BindableFunction = Instance.new("BindableFunction")

BindableFunction.Name = "AddBlacklistArrayBindable"
BindableFunction.OnInvoke = addBlacklistArray
BindableFunction.Parent = script

local function GetFullAssembly(p2)
    local fullAssembly = {}
    local t4 = { p2 }
    local seen = {
        [p2] = true
    }
    local t5 = {}

    repeat
        local v8 = table.remove(t4)

        table.insert(fullAssembly, v8)

        for _, joint in pairs(v8:GetJoints()) do
            local Constraint = joint:IsA("Constraint")
            local Part0, Part1

            if Constraint then
                local Attachment0 = joint.Attachment0
                local Attachment1 = joint.Attachment1

                Part0 = Attachment0 and Attachment0.Parent
                Part1 = Attachment1 and Attachment1.Parent
            else
                Part0 = joint.Part0
                Part1 = joint.Part1
            end

            if Part0 and not seen[Part0] and Part0:IsA("BasePart") then
                seen[Part0] = true
                table.insert(t4, Part0)
            end

            if Part1 and not seen[Part1] and Part1:IsA("BasePart") then
                seen[Part1] = true
                table.insert(t4, Part1)
            end
        end

        if not t5[v8] then
            t5[v8] = true

            for _, connectedPart in pairs(v8:GetConnectedParts(true)) do
                if not seen[connectedPart] then
                    seen[connectedPart] = true
                    t5[connectedPart] = true
                    table.insert(t4, connectedPart)
                end
            end
        end
    until #t4 <= 0

    return fullAssembly
end

local v4, v9, v10

CurrentCamera:GetPropertyChangedSignal("CameraSubject"):Connect(function()
    local CameraSubject = CurrentCamera.CameraSubject

    if CameraSubject:IsA("Humanoid") then
        v9 = CameraSubject.RootPart
    elseif CameraSubject:IsA("BasePart") then
        v9 = CameraSubject
    else
        v9 = nil
    end

    if v10 then
        v10()
    end

    if v9 then
        v10 = addBlacklistArray((GetFullAssembly(v9)))
    end
end)

local function canOcclude(part)
    return 1 - (1 - part.Transparency) * (1 - part.LocalTransparencyModifier) < 0.25
        and part.CanCollide
        and v4 ~= (part:GetRootPart() or part)
        and not part:IsA("TrussPart")
end

local t3 = { Vector2.new(0.4, 0), Vector2.new(-0.4, 0), Vector2.new(0, -0.4), Vector2.new(0, 0.4), Vector2.new(0, 0.2) }

local function getCollisionPoint(p, p3)
    local v11 = #t1
    local hit, position = workspace:FindPartOnRayWithIgnoreList(new(p, p3), t1, false, true)

    if hit then
        if hit.CanCollide then
            local v12 = t1

            for i = #v12, v11 + 1, -1 do
                v12[i] = nil
            end

            return position, true
        end

        t1[#t1 + 1] = hit
    end

    if not hit then
        local v13 = t1

        for i2 = #v13, v11 + 1, -1 do
            v13[i2] = nil
        end

        return p + p3, false
    end

    --[[ unverified: irreducible region — fallback structurer emitted blocks [1] ]]
    --[[ end unverified ]]
end

local function queryPoint(p4, p5, p6, p7)
    debug.profilebegin("queryPoint")

    local v14 = #t1

    p6 += NearPlaneZ

    local v15 = p4 + p5 * p6
    local n2 = (1/0)
    local n3 = (1/0)
    local current = p4
    local n4 = 0

    repeat
        local hit, position = workspace:FindPartOnRayWithIgnoreList(new(current, v15 - current), t1, false, true)

        n4 += 1

        if hit then
            local v17 = n4 >= 64

            if 1 - (1 - hit.Transparency) * (1 - hit.LocalTransparencyModifier) < 0.25
                and hit.CanCollide
                and v4 ~= (hit:GetRootPart() or hit)
                and not hit:IsA("TrussPart") or v17 then
                local ignoreList = { hit }
                local hit = workspace:FindPartOnRayWithWhitelist(new(v15, position - v15), ignoreList, true)
                local distance = (position - p4).Magnitude

                if hit and not v17 then
                    if if p7 then workspace:FindPartOnRayWithWhitelist(new(p7, v15 - p7), ignoreList, true)
                        or workspace:FindPartOnRayWithWhitelist(new(v15, p7 - v15), ignoreList, true) else false then
                        n3 = distance
                    elseif p6 < n2 then
                        n2 = distance
                    end
                else
                    n3 = distance
                end
            end

            t1[#t1 + 1] = hit
            current = position - p5 * 0.001
        end
    until n3 < (1/0) or not hit

    local v16 = t1

    for i = #v16, v14 + 1, -1 do
        v16[i] = nil
    end

    debug.profileend()

    return n2 - NearPlaneZ, n3 - NearPlaneZ
end

local function queryViewport(cframe, p8)
    debug.profilebegin("queryViewport")

    local p = cframe.p
    local rightVector = cframe.rightVector
    local upVector = cframe.upVector
    local v18 = -cframe.lookVector
    local ViewportSize = CurrentCamera.ViewportSize
    local n5 = (1/0)
    local n6 = (1/0)

    for i = 0, 1 do
        local v19 = rightVector * ((i - 0.5) * v1)

        for j = 0, 1 do
            local v20 = p + NearPlaneZ * (v19 + upVector * ((j - 0.5) * v5))
            local Origin = CurrentCamera:ViewportPointToRay(ViewportSize.x * i, ViewportSize.y * j).Origin
            local v21, v22 = queryPoint(v20, v18, p8, Origin)

            if v22 < n5 then
                n5 = v22
            end

            if v21 < n6 then
                n6 = v21
            end
        end
    end

    debug.profileend()

    return n6, n5
end

local function testPromotion(cframe, p9, p10)
    debug.profilebegin("testPromotion")

    local p = cframe.p
    local rightVector = cframe.rightVector
    local upVector = cframe.upVector
    local v23 = -cframe.lookVector

    debug.profilebegin("extrapolate")

    local distance = (getCollisionPoint(p, p10.posVelocity * 1.25) - p).Magnitude
    local speed = p10.posVelocity.magnitude

    for i = 0, min(1.25, p10.rotVelocity.magnitude + distance / speed), 0.0625 do
        local v24 = p10.extrapolate(i)

        if p9 <= queryPoint(v24.p, -v24.lookVector, p9) then
            return false
        end
    end

    debug.profileend()
    debug.profilebegin("testOffsets")

    for _, value in ipairs(t3) do
        local collisionPoint = getCollisionPoint(p, rightVector * value.x + upVector * value.y)

        if queryPoint(collisionPoint, (p + v23 * p9 - collisionPoint).Unit, p9) == (1/0) then
            return false
        end
    end

    debug.profileend()
    debug.profileend()

    return true
end

local function Popper(cframe, p11, p12)
    debug.profilebegin("popper")
    v4 = v9 and v9:GetRootPart() or v9

    local v25 = p11
    local v26, v27 = queryViewport(cframe, p11)

    if v27 < v25 then
        v25 = v27
    end

    if v26 < v25 and testPromotion(cframe, p11, p12) then
        v25 = v26
    end

    v4 = nil
    debug.profileend()

    return v25
end

return Popper
