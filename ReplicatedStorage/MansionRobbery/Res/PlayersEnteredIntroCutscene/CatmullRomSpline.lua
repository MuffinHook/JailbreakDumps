local TweenService = game:GetService("TweenService")
local CatmullRomSpline = {}
local t1 = {}

function CatmullRomSpline.new(points: table?, tension: number?)
    local t2 = {}

    t2.Tension = tension or 0.5
    t2.Points = {}
    t2.GlobalPoints = {}
    t2.LengthIterations = 2000
    t2.LengthIndices = {}
    t2.Length = 0
    t2.ConnectedSplines = {}

    if points ~= nil then
        for _, point in pairs(points) do
            t1.AddPoint(t2, point)
        end
    end

    setmetatable(t2, {
        __index = t1,
        __newindex = function(_, _, _)
            error("Cannot add new indices to CatmullRomSplineObject!")
        end
    })

    return t2
end

function t1.ChangeTension(self: table, tension: number)
    if type(tension) ~= "number" then
        error("CatmullRomSpline:ChangeTension() expected a number as an input, got " .. tostring(tension) .. "!")
    end

    self.Tension = tension
    t1.UpdateLength(self)
end

function t1.ChangeAllSplineTensions(self: table, tension: number)
    if type(tension) ~= "number" then
        error("CatmullRomSpline:ChangeAllSplineTensions() expected a number as an input, got " .. tostring(tension) .. "!")
    end

    local Splines = t1.GetSplines(self)

    for _, spline in pairs(Splines) do
        spline:ChangeTension(tension)
    end
end

function t1.AddPoint(self: table, point, p7: number?)
    local Points = self.Points

    local function checkIfPointsMatch(p8)
        local points = t1._getPoints(self)

        for _, point in pairs(points) do
            if typeof(point) ~= typeof(p8) then
                return false
            end
        end

        return true
    end

    if #Points == 4 then
        if typeof(point) == "number" or typeof(point) == "Vector2" or typeof(point) == "Vector3" then
            if checkIfPointsMatch(point) then
                local Splines = t1.GetSplines(self)
                local spline = Splines[#Splines]
                local connectedSpline = CatmullRomSpline.new({
                    spline.Points[2],
                    spline.Points[3],
                    spline.Points[4],
                    point
                }, spline.Tension)

                t1.ConnectSpline(self, connectedSpline)
            end
        elseif point:IsA("BasePart") and checkIfPointsMatch(point.Position) then
            local Splines = t1.GetSplines(self)
            local spline = Splines[#Splines]
            local connectedSpline = CatmullRomSpline.new({ spline.Points[2], spline.Points[3], spline.Points[4], point }, spline.Tension)

            t1.ConnectSpline(self, connectedSpline)
        end
    elseif typeof(point) == "number" or typeof(point) == "Vector2" or typeof(point) == "Vector3" then
        if checkIfPointsMatch(point) then
            table.insert(Points, p7 or #Points + 1, point)
        end
    elseif point:IsA("BasePart") then
        if checkIfPointsMatch(point.Position) then
            table.insert(Points, p7 or #Points + 1, point)
        end
    else
        error("Invalid input received for CatmullRomSpline:AddPoint(), expected Vector3 or BasePart, got " .. tostring(point) .. "!")
    end

    if #Points == 4 then
        t1.UpdateLength(self)
    end
end

function t1.RemovePoint(self, point)
    local Splines = t1.GetSplines(self)

    for _, spline in pairs(Splines) do
        local index = table.find(spline.Points, point)

        if index then
            table.remove(spline.Points, index)
        end
    end
end

function t1._getPoints(self)
    local points = {}

    for i = 1, #self.Points do
        points[i] = typeof(self.Points[i]) == "Instance" and self.Points[i].Position or self.Points[i]
    end

    return points
end

function t1.ConnectSpline(self, connectedSpline)
    local Points = connectedSpline.Points
    local Splines = t1.GetSplines(self)
    local Points2 = Splines[#Splines].Points

    local function checkIfPointsMatch(p12)
        local points = t1._getPoints(self)

        for _, point in pairs(points) do
            if typeof(point) ~= typeof(p12) then
                return false
            end
        end

        return true
    end

    if not checkIfPointsMatch((typeof(Points2[1]) == "number" or typeof(Points2[1]) == "Vector3") and Points2[1]
        or Points2[1].Position) then
        error("Cannot connect the spline because the splines do not have the same types of points!")
    end

    if Points2[2] == Points[1] and Points2[3] == Points[2] and Points2[4] == Points[3] then
        table.insert(self.ConnectedSplines, connectedSpline)
        t1.UpdateLength(self)
    else
        error("Cannot connect the spline because the splines do not share 3 common points!")
    end
end

function t1.GetSplines(self)
    local splines = { self }

    for i = 1, #self.ConnectedSplines do
        table.insert(splines, self.ConnectedSplines[i])
    end

    return splines
end

function t1.GetSplineAt(self: table, p15: number)
    local Splines = t1.GetSplines(self)

    local function percentage(p16: number, p17: number, p18: number)
        local v6 = 1 / (p18 - p17)

        return v6 * p16 - v6 * p18 + 1
    end

    if type(p15) ~= "number" then
        error("CatmullRomSpline:GetSplineAt() expected a number as an input, got " .. tostring(p15) .. "!")
    end

    if #Splines == 1 then
        return self, p15
    end

    local v1 = 1 / #Splines

    if p15 <= 0 then
        return self, p15 * v1
    end

    if p15 >= 1 then
        return Splines[#Splines], (p15 - 1) * v1 + 1
    end

    local v2 = math.ceil(p15 * #Splines)
    local spline = Splines[v2]
    local v3 = (v2 - 1) * v1
    local v4 = v2 * v1
    local v5 = 1 / (v4 - v3)

    return spline, v5 * p15 - v5 * v4 + 1
end

function t1.UpdateLength(self, p20)
    local n1 = 0
    local allPoints = {}
    local Splines = t1.GetSplines(self)

    for key, spline in pairs(Splines) do
        local points = t1._getPoints(spline)

        if #points ~= 4 then
            error("Cannot get the length of the CatmullRomSpline object, expected 4 control points for all splines, got " .. tostring(#allPoints) .. " points for spline " .. tostring(key) .. "!")
        end

        for _, point in pairs(points) do
            table.insert(allPoints, point)
        end
    end

    local LengthIterations = self.LengthIterations
    local lengthIndices = {}

    for i = 1, LengthIterations do
        if p20 and i % p20 == 0 then
            task.wait()
        end

        local Derivative = t1.CalculateDerivativeAt(self, (i - 1) / (LengthIterations - 1))

        if typeof(Derivative) == "number" then
            n1 += Derivative * (1 / LengthIterations)
        else
            n1 += Derivative.Magnitude * (1 / LengthIterations)
        end

        table.insert(lengthIndices, { (i - 1) / (LengthIterations - 1), n1, Derivative })
    end

    self.Length = n1
    self.LengthIndices = lengthIndices
end

function t1.CalculatePositionAt(self: table, p22: number)
    if type(p22) ~= "number" then
        error("The given t value in CatmullRomSpline:CalculatePositionAt() was not between 0 and 1, got " .. tostring(p22) .. "!")
    end

    self, p22 = t1.GetSplineAt(self, p22)

    local points = t1._getPoints(self)

    if #points ~= 4 then
        error("The CatmullRomSpline object has an invalid number of points (" .. tostring(#points) .. "), expected 4 points!")
    end

    local Tension = self.Tension
    local point = points[2]
    local v7 = Tension * (points[3] - points[1])
    local v8 = 3 * (points[3] - points[2]) - Tension * (points[4] - points[2]) - 2 * Tension * (points[3] - points[1])
    local v9 = -2 * (points[3] - points[2]) + Tension * (points[4] - points[2]) + Tension * (points[3] - points[1])

    return point + v7 * p22 + v8 * p22 ^ 2 + v9 * p22 ^ 3
end

function t1.CalculatePositionRelativeToLength(self: table, value: number)
    if type(value) ~= "number" then
        error("CatmullRomSpline:CalculatePositionRelativeToLength() only accepts a number, got " .. tostring(value) .. "!")
    end

    local Points = self.Points

    if #Points == 4 then
        local Length = self.Length
        local LengthIndices = self.LengthIndices
        t1._getPoints(self)
        local v10 = Length * value
        local v11, v14

        for v15, v16 in ipairs(LengthIndices) do
            if v10 - v16[2] <= 0 or v15 == #LengthIndices then
                v11 = v15
                v14 = v16
                break
            end
        end

        local v12 = LengthIndices[v11 - 1]
        local Position, Position2

        if v12 then
            Position = t1.CalculatePositionAt(self, LengthIndices[v11 - 1][1])
            Position2 = t1.CalculatePositionAt(self, v14[1])
        else
            Position = t1.CalculatePositionAt(self, v14[1])
            Position2 = t1.CalculatePositionAt(self, LengthIndices[v11 + 1][1])
        end

        if typeof(Position) == "number" and typeof(Position2) == "number" then
            local v17 = (v14[2] - v10) / (Position2 - Position)

            return Position + (Position2 - Position) * (1 - v17)
        end

        local v13 = (v14[2] - v10) / (Position2 - Position).Magnitude

        return Position + (Position2 - Position) * (1 - v13)
    end

    error("The CatmullRomSpline object has an invalid number of points (" .. tostring(#Points) .. "), expected 4 points!")
end

function t1.CalculateDerivativeAt(self: table, p25: number)
    if type(p25) ~= "number" then
        error("The given t value in CatmullRomSpline:CalculateDerivativeAt() was not between 0 and 1, got " .. tostring(p25) .. "!")
    end

    self, p25 = t1.GetSplineAt(self, p25)

    local points = t1._getPoints(self)

    if #points ~= 4 then
        error("The CatmullRomSpline object has an invalid number of points (" .. tostring(#points) .. "), expected 4 points!")
    end

    local Tension = self.Tension
    local v18 = Tension * (points[3] - points[1])
    local v19 = 3 * (points[3] - points[2]) - Tension * (points[4] - points[2]) - 2 * Tension * (points[3] - points[1])
    local v20 = -2 * (points[3] - points[2]) + Tension * (points[4] - points[2]) + Tension * (points[3] - points[1])

    return v18 + 2 * v19 * p25 + 3 * v20 * p25 ^ 2
end

function t1.CalculateDerivativeRelativeToLength(self: table, value: number)
    if type(value) ~= "number" then
        error("CatmullRomSpline:CalculateDerivativeRelativeToLength() only accepts a number, got " .. tostring(value) .. "!")
    end

    local Points = self.Points

    if #Points == 4 then
        local Length = self.Length
        local LengthIndices = self.LengthIndices
        t1._getPoints(self)
        local v21 = Length * value
        local v22, v25

        for v26, v27 in ipairs(LengthIndices) do
            if v21 - v27[2] <= 0 or v26 == #LengthIndices then
                v22 = v26
                v25 = v27
                break
            end
        end

        local v23 = LengthIndices[v22 - 1]
        local Derivative, Derivative2

        if v23 then
            Derivative = t1.CalculateDerivativeAt(self, LengthIndices[v22 - 1][1])
            Derivative2 = t1.CalculateDerivativeAt(self, v25[1])
        else
            Derivative = t1.CalculateDerivativeAt(self, v25[1])
            Derivative2 = t1.CalculateDerivativeAt(self, LengthIndices[v22 + 1][1])
        end

        local v24 = if typeof(Derivative) == "number" and typeof(Derivative2) == "number" then if math.abs(Derivative2 - Derivative) > 0 then (v25[2] - v21) / (Derivative2 - Derivative) else 0 elseif (Derivative2 - Derivative).Magnitude > 0 then (v25[2] - v21) / (Derivative2 - Derivative).Magnitude else 0

        return Derivative + (Derivative2 - Derivative) * (1 - v24)
    end

    error("The CatmullRomSpline object has an invalid number of points (" .. tostring(#Points) .. "), expected 4 points!")
end

function t1.CreateTween(p27: table, p28, p29, p30: table, p31: boolean?)
    if typeof(p28) ~= "Instance" then
        error("CatmullRomSplineObject:CreateTween() expected an instance as the first input, got " .. tostring(p28) .. "!")
    end

    if typeof(p29) ~= "TweenInfo" then
        error("CatmullRomSplineObject:CreateTween() expected a TweenInfo object as the second input, got " .. tostring(p29) .. "!")
    end

    local v28 = true

    for _, value in pairs(p30) do
        local ok, result = pcall(function()
            return p28[value]
        end)

        if not ok or result == nil then
            v28 = false
        end
    end

    if not v28 then
        error("CatmullRomSplineObject:CreateTween() was given properties in the property table that do not belong to the instance!")
    end

    local NumberValue = Instance.new("NumberValue")
    local tween = TweenService:Create(NumberValue, p29, {
        Value = 1
    })
    local connection

    tween.Changed:Connect(function(property)
        if property == "PlaybackState" then
            if tween.PlaybackState == Enum.PlaybackState.Playing then
                connection = NumberValue.Changed:Connect(function(value)
                    for _, v29 in pairs(p30) do
                        local v30 = p31 and t1.CalculatePositionRelativeToLength(p27, value)
                            or t1.CalculatePositionAt(p27, value)
                        local v31 = p31 and t1.CalculateDerivativeRelativeToLength(p27, value)
                            or t1.CalculateDerivativeAt(p27, value)
                        local v32 = typeof(v30) == "Vector3" and typeof(v31) == "Vector3" and CFrame.new(v30, v30 + v31)
                            or v30

                        if typeof(p28[v29]) == "number" or typeof(p28[v29] == "Vector2") or typeof(p28[v29]) == "CFrame" then
                            p28[v29] = v32
                        elseif typeof(p28[v29] == "Vector3") then
                            p28[v29] = v32.Position
                        else
                            error("CatmullRomSplineObject:CreateTween() could not set the value of the instance property " .. tostring(v29) .. ", not a numerical value!")
                        end
                    end
                end)
            elseif connection ~= nil then
                connection:Disconnect()
                connection = nil
            end
        end
    end)

    return tween
end

return CatmullRomSpline
