local Players = game:GetService("Players")
local t1 = {
    LIMBS = 2,
    MOVEMENT = 3,
    CORNERS = 4,
    CIRCLE1 = 5,
    CIRCLE2 = 6,
    LIMBMOVE = 7,
    SMART_CIRCLE = 8,
    CHAR_OUTLINE = 9
}
local t2 = {
    Head = true,
    ["Left Arm"] = true,
    ["Right Arm"] = true,
    ["Left Leg"] = true,
    ["Right Leg"] = true,
    LeftLowerArm = true,
    RightLowerArm = true,
    LeftUpperLeg = true,
    RightUpperLeg = true
}
local t3 = { Vector3.new(1, 1, -1), Vector3.new(1, -1, -1), Vector3.new(-1, -1, -1), Vector3.new(-1, 1, -1) }

local function AssertTypes(mode, ...)
    local seen = {}
    local v1 = ""

    for _, value in pairs({ ... }) do
        seen[value] = true
        v1 ..= (if v1 == "" then "" else " or ") .. value
    end

    local modeType = type(mode)

    assert(seen[modeType], v1 .. " type expected, got: " .. modeType)
end

local function Det3x3(p1: number, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number, p8: number, p9: number)
    return p1 * (p5 * p9 - p6 * p8) - p2 * (p4 * p9 - p6 * p7) + p3 * (p4 * p8 - p5 * p7)
end

local function RayIntersection(p10: vector, direction: vector, p11: vector, p12: vector)
    local cross = direction:Cross(p12)
    local v2 = p11.X - p10.X
    local v3 = p11.Y - p10.Y
    local v4 = p11.Z - p10.Z
    local X = direction.X
    local v5 = -p12.X
    local X2 = cross.X
    local Y = direction.Y
    local v6 = -p12.Y
    local Y2 = cross.Y
    local Z = direction.Z
    local v7 = -p12.Z
    local Z2 = cross.Z
    local v8 = X * (v6 * Z2 - Y2 * v7) - v5 * (Y * Z2 - Y2 * Z) + X2 * (Y * v7 - v6 * Z)

    if v8 == 0 then
        return Vector3.new(0, 0, 0)
    end

    local v9 = -p12.X
    local X3 = cross.X
    local v10 = -p12.Y
    local Y3 = cross.Y
    local v11 = -p12.Z
    local Z3 = cross.Z
    local v12 = (v2 * (v10 * Z3 - Y3 * v11) - v9 * (v3 * Z3 - Y3 * v4) + X3 * (v3 * v11 - v10 * v4)) / v8
    local X4 = direction.X
    local X5 = cross.X
    local Y4 = direction.Y
    local Y5 = cross.Y
    local Z4 = direction.Z
    local Z5 = cross.Z
    local v13 = (X4 * (v3 * Z5 - Y5 * v4) - v2 * (Y4 * Z5 - Y5 * Z4) + X5 * (Y4 * v4 - v3 * Z4)) / v8
    local v14 = p10 + v12 * direction
    local v15 = p11 + v13 * p12
    local v16 = v14 + (v15 - v14) * 0.5

    if (v15 - v14).Magnitude < 0.25 then
        return v16
    end

    return Vector3.new(0, 0, 0)
end

local BaseOcclusion = require(script.Parent:WaitForChild("BaseOcclusion"))
local self = setmetatable({}, BaseOcclusion)

self.__index = self

function self.new()
    local v17 = setmetatable(BaseOcclusion.new(), self)

    v17.char = nil
    v17.humanoidRootPart = nil
    v17.torsoPart = nil
    v17.headPart = nil
    v17.childAddedConn = nil
    v17.childRemovedConn = nil
    v17.behaviors = {}
    v17.behaviors[t1.LIMBS] = v17.LimbBehavior
    v17.behaviors[t1.MOVEMENT] = v17.MoveBehavior
    v17.behaviors[t1.CORNERS] = v17.CornerBehavior
    v17.behaviors[t1.CIRCLE1] = v17.CircleBehavior
    v17.behaviors[t1.CIRCLE2] = v17.CircleBehavior
    v17.behaviors[t1.LIMBMOVE] = v17.LimbMoveBehavior
    v17.behaviors[t1.SMART_CIRCLE] = v17.SmartCircleBehavior
    v17.behaviors[t1.CHAR_OUTLINE] = v17.CharacterOutlineBehavior
    v17.mode = t1.SMART_CIRCLE
    v17.behaviorFunction = v17.SmartCircleBehavior
    v17.savedHits = {}
    v17.trackedLimbs = {}
    v17.camera = game.Workspace.CurrentCamera
    v17.enabled = false

    return v17
end

function self:Enable(enabled)
    self.enabled = enabled

    if not enabled then
        self:Cleanup()
    end
end

function self.GetOcclusionMode(_)
    return Enum.DevCameraOcclusionMode.Invisicam
end

function self:LimbBehavior(p16)
    for key, _ in pairs(self.trackedLimbs) do
        p16[#p16 + 1] = key.Position
    end
end

function self:MoveBehavior(p18)
    for i = 1, 3 do
        local humanoidRootPartPosition = self.humanoidRootPart.Position
        local Velocity = self.humanoidRootPart.Velocity
        local v18 = Vector3.new(Velocity.X, 0, Velocity.Z).Magnitude / 2

        p18[#p18 + 1] = humanoidRootPartPosition + (i - 1) * self.humanoidRootPart.CFrame.lookVector * v18
    end
end

function self:CornerBehavior(p20)
    local CFrame = self.humanoidRootPart.CFrame
    local CFrame_2Position = CFrame.Position
    local v19 = CFrame - CFrame_2Position
    local v20 = self.char:GetExtentsSize() / 2

    p20[#p20 + 1] = CFrame_2Position

    for i = 1, #t3 do
        p20[#p20 + 1] = CFrame_2Position + v19 * (v20 * t3[i])
    end
end

function self:CircleBehavior(p22)
    local CFrame

    if self.mode == t1.CIRCLE1 then
        CFrame = self.humanoidRootPart.CFrame
    else
        local CoordinateFrame = self.camera.CoordinateFrame

        CFrame = CoordinateFrame - CoordinateFrame.Position + self.humanoidRootPart.Position
    end

    p22[#p22 + 1] = CFrame.Position

    for i = 0, 9 do
        local v21 = 0.6283185307179586 * i
        local v22 = Vector3.new(math.cos(v21), math.sin(v21), 0) * 3

        p22[#p22 + 1] = CFrame * v22
    end
end

function self:LimbMoveBehavior(p24)
    self:LimbBehavior(p24)
    self:MoveBehavior(p24)
end

function self:CharacterOutlineBehavior(p26)
    local direction = self.torsoPart.CFrame.upVector.unit
    local direction2 = self.torsoPart.CFrame.rightVector.unit

    p26[#p26 + 1] = self.torsoPart.CFrame.p
    p26[#p26 + 1] = self.torsoPart.CFrame.p + direction
    p26[#p26 + 1] = self.torsoPart.CFrame.p - direction
    p26[#p26 + 1] = self.torsoPart.CFrame.p + direction2
    p26[#p26 + 1] = self.torsoPart.CFrame.p - direction2

    if self.headPart then
        p26[#p26 + 1] = self.headPart.CFrame.p
    end

    local cframe = CFrame.new(
        Vector3.new(0, 0, 0),
        (Vector3.new(self.camera.CoordinateFrame.lookVector.X, 0, self.camera.CoordinateFrame.lookVector.Z))
    )
    local Position = self.torsoPart and self.torsoPart.Position or self.humanoidRootPart.Position
    local ignoreList = { self.torsoPart }

    if self.headPart then
        ignoreList[#ignoreList + 1] = self.headPart
    end

    for i = 1, 24 do
        local v23 = 6.283185307179586 * i / 24
        local v24 = cframe * (Vector3.new(math.cos(v23), math.sin(v23), 0) * 3)
        local vector = Vector3.new(v24.X, math.max(v24.Y, -2.25), v24.Z)
        local ray = Ray.new(Position + vector, -3 * vector)
        local hit, position = game.Workspace:FindPartOnRayWithWhitelist(ray, ignoreList, false)

        if hit then
            p26[#p26 + 1] = position + 0.2 * (Position - position).unit
        end
    end
end

function self:SmartCircleBehavior(p28)
    local direction = self.torsoPart.CFrame.upVector.unit
    local direction2 = self.torsoPart.CFrame.rightVector.unit

    p28[#p28 + 1] = self.torsoPart.CFrame.p
    p28[#p28 + 1] = self.torsoPart.CFrame.p + direction
    p28[#p28 + 1] = self.torsoPart.CFrame.p - direction
    p28[#p28 + 1] = self.torsoPart.CFrame.p + direction2
    p28[#p28 + 1] = self.torsoPart.CFrame.p - direction2

    if self.headPart then
        p28[#p28 + 1] = self.headPart.CFrame.p
    end

    local v25 = self.camera.CFrame - self.camera.CFrame.p
    local origin = Vector3.new(0, 0.5, 0) + (self.torsoPart and self.torsoPart.Position or self.humanoidRootPart.Position)

    for i = 1, 24 do
        local v26 = 0.2617993877991494 * i - 1.5707963267948966
        local v27 = origin + v25 * (Vector3.new(math.cos(v26), math.sin(v26), 0) * 2.5)
        local v28 = v27 - self.camera.CFrame.p
        local ray = Ray.new(origin, v27 - origin)
        local hit, position, normal = game.Workspace:FindPartOnRayWithIgnoreList(ray, { self.char }, false, false)
        local v29 = v27

        if hit then
            local v30 = position + 0.1 * normal.unit
            local v31 = v30 - origin
            local direction = v31:Cross(v28).unit:Cross(normal).unit
            local direction2 = (v30 - self.camera.CFrame.p).unit

            if v31.unit:Dot(-direction) < v31.unit:Dot(direction2) then
                v29 = RayIntersection(v30, direction, v27, v28)

                if v29.Magnitude > 0 then
                    local ray2 = Ray.new(v30, v29 - v30)
                    local hit, position, normal = game.Workspace:FindPartOnRayWithIgnoreList(ray2, { self.char }, false, false)

                    if hit then
                        v29 = position + 0.1 * normal.unit
                    end
                else
                    v29 = v30
                end
            else
                v29 = v30
            end

            local ray2 = Ray.new(origin, v29 - origin)
            local hit, position = game.Workspace:FindPartOnRayWithIgnoreList(ray2, { self.char }, false, false)

            if hit then
                v29 = position - 0.1 * (v29 - origin).unit
            end
        end

        p28[#p28 + 1] = v29
    end
end

function self:CheckTorsoReference()
    if self.char then
        self.torsoPart = self.char:FindFirstChild("Torso")

        if not self.torsoPart then
            self.torsoPart = self.char:FindFirstChild("UpperTorso")

            if not self.torsoPart then
                self.torsoPart = self.char:FindFirstChild("HumanoidRootPart")
            end
        end

        self.headPart = self.char:FindFirstChild("Head")
    end
end

function self:CharacterAdded(char, player)
    if player ~= Players.LocalPlayer then
        return
    end

    if self.childAddedConn then
        self.childAddedConn:Disconnect()
        self.childAddedConn = nil
    end

    if self.childRemovedConn then
        self.childRemovedConn:Disconnect()
        self.childRemovedConn = nil
    end

    self.char = char
    self.trackedLimbs = {}

    local function childAdded(child)
        if child:IsA("BasePart") then
            if t2[child.Name] then
                self.trackedLimbs[child] = true
            end

            if child.Name == "Torso" or child.Name == "UpperTorso" then
                self.torsoPart = child
            end

            if child.Name == "Head" then
                self.headPart = child
            end
        end
    end

    local function childRemoved(child)
        self.trackedLimbs[child] = nil
        self:CheckTorsoReference()
    end

    self.childAddedConn = char.ChildAdded:Connect(childAdded)
    self.childRemovedConn = char.ChildRemoved:Connect(childRemoved)

    for _, child in pairs(self.char:GetChildren()) do
        if child:IsA("BasePart") then
            if t2[child.Name] then
                self.trackedLimbs[child] = true
            end

            if child.Name == "Torso" or child.Name == "UpperTorso" then
                self.torsoPart = child
            end

            if child.Name == "Head" then
                self.headPart = child
            end
        end
    end
end

function self:SetMode(mode: number)
    AssertTypes(mode, "number")

    for _, value in pairs(t1) do
        if value == mode then
            self.mode = mode
            self.behaviorFunction = self.behaviors[self.mode]

            return
        end
    end

    error("Invalid mode number")
end

function self:GetObscuredParts()
    return self.savedHits
end

function self:Cleanup()
    for key, savedHit in pairs(self.savedHits) do
        key.LocalTransparencyModifier = savedHit
    end
end

function self:Update(_: number, p36: CFrame, p37: CFrame)
    if not self.enabled or not self.char then
        return p36, p37
    end

    self.camera = game.Workspace.CurrentCamera

    if not self.humanoidRootPart then
        local Humanoid = self.char:FindFirstChildOfClass("Humanoid")

        if Humanoid and Humanoid.RootPart then
            self.humanoidRootPart = Humanoid.RootPart

            local connection

            connection = self.humanoidRootPart.AncestryChanged:Connect(function(child, parent)
                if child == self.humanoidRootPart and not parent then
                    self.humanoidRootPart = nil

                    if connection and connection.Connected then
                        connection:Disconnect()
                        connection = nil
                    end
                end
            end)

            if not self.torsoPart then
                self:CheckTorsoReference()

                if not self.torsoPart then
                    return p36, p37
                end
            end

            local t4 = {}

            self.behaviorFunction(self, t4)

            local seen = {}
            local t5 = { self.char }

            local function add(p38)
                seen[p38] = true

                if not self.savedHits[p38] then
                    self.savedHits[p38] = p38.LocalTransparencyModifier
                end
            end

            local n1 = 0
            local t6 = {}
            local n2 = 0.75
            local n3 = 0.75
            local PartsObscuringTarget = self.camera:GetPartsObscuringTarget({
                self.headPart and self.headPart.CFrame.p or t4[1],
                self.torsoPart and self.torsoPart.CFrame.p or t4[2]
            }, t5)

            for i = 1, #PartsObscuringTarget do
                local v32 = PartsObscuringTarget[i]

                n1 += 1
                t6[v32] = true

                for _, child in pairs(v32:GetChildren()) do
                    if child:IsA("Decal") or child:IsA("Texture") then
                        n1 += 1
                        break
                    end
                end
            end

            if n1 > 0 then
                n2 = math.pow(0.375 / n1 + 0.375, 1 / n1)
                n3 = math.pow(0.25 / n1 + 0.25, 1 / n1)
            end

            local PartsObscuringTarget2 = self.camera:GetPartsObscuringTarget(t4, t5)
            local t7 = {}

            for i2 = 1, #PartsObscuringTarget2 do
                local v33 = PartsObscuringTarget2[i2]

                t7[v33] = t6[v33] and n2 or n3

                if v33.Transparency < t7[v33] then
                    seen[v33] = true

                    if not self.savedHits[v33] then
                        self.savedHits[v33] = v33.LocalTransparencyModifier
                    end
                end

                for _, child2 in pairs(v33:GetChildren()) do
                    if (child2:IsA("Decal") or child2:IsA("Texture")) and child2.Transparency < t7[v33] then
                        t7[child2] = t7[v33]
                        seen[child2] = true

                        if not self.savedHits[child2] then
                            self.savedHits[child2] = child2.LocalTransparencyModifier
                        end
                    end
                end
            end

            for v34, savedHit in pairs(self.savedHits) do
                if seen[v34] then
                    v34.LocalTransparencyModifier = v34.Transparency < 1
                        and (t7[v34] - v34.Transparency) / (1 - v34.Transparency)
                        or 0
                else
                    v34.LocalTransparencyModifier = savedHit
                    self.savedHits[v34] = nil
                end
            end

            return p36, p37
        end

        self.humanoidRootPart = self.char:FindFirstChild("HumanoidRootPart")

        if not self.humanoidRootPart then
            return p36, p37
        end

        local connection

        connection = self.humanoidRootPart.AncestryChanged:Connect(function(child, parent)
            if child == self.humanoidRootPart and not parent then
                self.humanoidRootPart = nil

                if connection and connection.Connected then
                    connection:Disconnect()
                    connection = nil
                end
            end
        end)
    end

    if not self.torsoPart then
        self:CheckTorsoReference()

        if not self.torsoPart then
            return p36, p37
        end
    end

    local t4 = {}

    self.behaviorFunction(self, t4)

    local seen = {}
    local t5 = { self.char }

    local function add(p38)
        seen[p38] = true

        if not self.savedHits[p38] then
            self.savedHits[p38] = p38.LocalTransparencyModifier
        end
    end

    local n1 = 0
    local t6 = {}
    local n2 = 0.75
    local n3 = 0.75
    local p = self.headPart and self.headPart.CFrame.p or t4[1]
    local p2 = self.torsoPart and self.torsoPart.CFrame.p or t4[2]

    camera = self.camera
    v35 = p
    v36 = p2
    t8 = { v35, v36 }
    v37 = t5
    PartsObscuringTarget3 = camera:GetPartsObscuringTarget(t8, v37)
    PartsObscuringTarget = PartsObscuringTarget3

    for i = 1, #PartsObscuringTarget do
        v32 = PartsObscuringTarget[i]
        n1 += 1
        v38 = true
        t6[v32] = v38

        for _, child in pairs(v32:GetChildren()) do
            if child:IsA("Decal") or child:IsA("Texture") then
                n1 += 1
                break
            end
        end
    end

    if n1 > 0 then
        n2 = math.pow(0.375 / n1 + 0.375, 1 / n1)
        n3 = math.pow(0.25 / n1 + 0.25, 1 / n1)
    end

    camera2 = self.camera
    v39 = t4
    v40 = t5
    PartsObscuringTarget4 = camera2:GetPartsObscuringTarget(v39, v40)
    PartsObscuringTarget2 = PartsObscuringTarget4
    t7 = {}

    for i2 = 1, #PartsObscuringTarget2 do
        local v33 = PartsObscuringTarget2[i2]

        t7[v33] = t6[v33] and n2 or n3

        if v33.Transparency < t7[v33] then
            seen[v33] = true

            if not self.savedHits[v33] then
                self.savedHits[v33] = v33.LocalTransparencyModifier
            end
        end

        for _, child2 in pairs(v33:GetChildren()) do
            if not child2:IsA("Decal") then
                if child2:IsA("Texture") then
                    Transparency = child2.Transparency
                    v41 = t7[v33]

                    if Transparency < v41 then
                        t7[child2] = t7[v33]
                        seen[child2] = true

                        if not self.savedHits[child2] then
                            self.savedHits[child2] = child2.LocalTransparencyModifier
                        end
                    end
                end
            elseif child2.Transparency < t7[v33] then
                t7[child2] = t7[v33]
                seen[child2] = true

                if not self.savedHits[child2] then
                    self.savedHits[child2] = child2.LocalTransparencyModifier
                end
            end
        end
    end

    for v34, savedHit in pairs(self.savedHits) do
        if seen[v34] then
            v34.LocalTransparencyModifier = v34.Transparency < 1
                and (t7[v34] - v34.Transparency) / (1 - v34.Transparency)
                or 0
        else
            v34.LocalTransparencyModifier = savedHit
            self.savedHits[v34] = nil
        end
    end

    return p36, p37
end

return self
