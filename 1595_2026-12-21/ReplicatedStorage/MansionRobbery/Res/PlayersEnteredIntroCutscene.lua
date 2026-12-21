local TweenService = game:GetService("TweenService")

local function warnf(p1, ...)
    warn(string.format(p1, ...))
end

local CurveData = script.Curve:FindFirstChild("CurveData") and require(script.Curve.CurveData)
local CatmullRomSpline = script:FindFirstChild("CatmullRomSpline") and require(script.CatmullRomSpline)
local GraphBezier = require(script.GraphBezier)
local Mathf = script:FindFirstChild("Mathf") and require(script.Mathf)
local UpVectorData = script.Curve:FindFirstChild("UpVectorData") and require(script.Curve.UpVectorData)
local TransformFunction = script.Curve:FindFirstChild("TransformFunction") and require(script.Curve.TransformFunction)
local graphBezier

if CurveData.AnimationKeyframes then
    local t2 = { unpack(CurveData.AnimationKeyframes) }

    table.sort(t2, function(a, b)
        return a.pos.X < b.pos.X
    end)

    if #t2 == 0 or t2[1].pos.X > 0 then
        table.insert(t2, 1, {
            pos = Vector2.new(0, 0),
            left = Vector2.new(-0.1, 0),
            right = Vector2.new(0.1, 0)
        })
    end

    if #t2 == 1 or t2[#t2].pos.X < 1 then
        table.insert(t2, {
            pos = Vector2.new(1, 1),
            left = Vector2.new(-0.1, 0),
            right = Vector2.new(0.1, 0)
        })
    end

    graphBezier = GraphBezier.new(t2)
end

local t1 = {}
local PlayersEnteredIntroCutscene = {}
local NumPoints = CurveData.Attributes.NumPoints

function PlayersEnteredIntroCutscene.GetCurveValueAt(self: table, p3: number)
    local GraphMinSpeed = self:_getAttribute("GraphMinSpeed") or 0
    local GraphMaxSpeed = self:_getAttribute("GraphMaxSpeed") or 1
    local v1 = math.clamp(self:_getCurveValueAt(p3), 0, 1)

    return (Mathf.Lerp(GraphMinSpeed, GraphMaxSpeed, v1))
end

function PlayersEnteredIntroCutscene.GetProgress(self: table, value: number, p5: number, p6: number)
    local v2, v3, v4 = self:_getProgress(value, p5)

    return self:_getTransformed(v2, v3, v4, t1, self.DeltaTime or p6 or 0.016666666666666666)
end

function PlayersEnteredIntroCutscene.GetProgressRaw(self: table, p8: number, p9: number, p10: number)
    local v5, v6, v7 = self:_getProgress(p8, p9)

    return self:_getTransformedRaw(v5, v6, v7, t1, self.DeltaTime or p10 or 0.016666666666666666)
end

function PlayersEnteredIntroCutscene.CreateTween(p11: table, p12, p13: number, callback: (...any) -> ...any)
    local NumberValue = Instance.new("NumberValue")
    local tween = TweenService:Create(NumberValue, p12, {
        Value = 1
    })

    tween:GetPropertyChangedSignal("PlaybackState"):connect(function()
        if tween.PlaybackState == Enum.PlaybackState.Playing then
            p11.LastTick = os.clock()
        end
    end)
    NumberValue:GetPropertyChangedSignal("Value"):connect(function()
        local now = os.clock()

        p11.DeltaTime = now - p11.LastTick
        p11.LastTick = now

        local Value = NumberValue.Value

        callback(p11:GetProgress(Value, p13))
    end)

    return tween
end

function PlayersEnteredIntroCutscene.Generate(self)
    local ControlPoints = CurveData.ControlPoints
    local PathClosed = CurveData.Attributes.PathClosed
    local catmullRomSpline

    if PathClosed == true then
        local controlPoints = {}

        for i = 1, #ControlPoints do
            table.insert(controlPoints, ControlPoints[i])
        end

        table.insert(controlPoints, ControlPoints[1])
        table.insert(controlPoints, ControlPoints[2])
        table.insert(controlPoints, ControlPoints[3])
        catmullRomSpline = CatmullRomSpline.new(controlPoints, CurveData.Attributes.Tension)
    else
        catmullRomSpline = CatmullRomSpline.new(ControlPoints, CurveData.Attributes.Tension)
    end

    catmullRomSpline.LengthIterations = CurveData.Attributes.LengthIterations or 2000
    catmullRomSpline:UpdateLength()
    self.Spline = catmullRomSpline
    self:_generatePointData()
end

function PlayersEnteredIntroCutscene._getAttribute(self: table, p16: string)
    return CurveData.Attributes[p16]
end

function PlayersEnteredIntroCutscene._getCurveValueAt(self: table, p18: number)
    if not graphBezier then
        return
    end

    return graphBezier:CalculateValueAt(p18)
end

function PlayersEnteredIntroCutscene._getProgress(self: table, p20: number, p21: number)
    local PathClosed = self:_getAttribute("PathClosed")
    local Position = self.Spline:CalculatePositionRelativeToLength(p20)
    local Derivative = self.Spline:CalculateDerivativeRelativeToLength(p20)
    local upVector = self:_getUpVector(p20, Position, Derivative)

    if UpVectorData then
        upVector = self:_twistUpvector(upVector, PathClosed, p20, Derivative, UpVectorData)
    end

    Position += upVector * (p21 or 0)

    return Position, Derivative, upVector
end

function PlayersEnteredIntroCutscene._getUpVector(self: table, p23: number, position: vector, derivative: vector)
    if not self.PointData then
        return Vector3.new(0, 1, 0)
    end

    local v8 = math.floor(p23 * NumPoints)
    local point = self.PointData.points[v8]

    if not point then
        return Vector3.new(0, 1, 0)
    end

    return CFrame.lookAt(position, position + derivative, point.upVector).UpVector
end

function PlayersEnteredIntroCutscene._getTwistAt(self: table, pathClosed: boolean, p25: number, upVectorData)
    local degrees, degrees2, tValue, tValue2, v9, v10

    for _, v11 in pairs(upVectorData.data) do
        local degrees3 = v11.degrees
        local tValue3 = v11.tValue

        if degrees3 ~= 1e-5 then
            if not v9 then
                v9 = v11
            end

            v10 = v11

            if not degrees2 then
                if tValue3 <= p25 then
                    degrees = degrees3
                    tValue = tValue3
                else
                    degrees2 = degrees3
                    tValue2 = tValue3
                end

                if degrees and degrees2 then
                    break
                end
            end
        end
    end

    if not pathClosed and degrees and not degrees2 then
        return degrees
    end

    if pathClosed then
        if degrees2 and not degrees then
            degrees = v10.degrees + (self.PointData.LoopAngleDiff or 0)
            tValue = v10.tValue - 1
        elseif degrees then
            if not degrees2 then
                degrees2 = v9.degrees - (self.PointData.LoopAngleDiff or 0)
                tValue2 = v9.tValue + 1
            end
        end
    end

    if degrees and degrees2 then
        local v12 = degrees + (degrees2 - degrees + 180) % 360 - 180

        return (Mathf.Lerp(degrees, v12, Mathf.PercentBetween(p25, tValue, tValue2)))
    end

    return 0
end

function PlayersEnteredIntroCutscene._twistUpvector(self: table, upVector: vector, pathClosed: boolean, p27: number, derivative: vector, upVectorData)
    if not self.PointData then
        return
    end

    local twist = self:_getTwistAt(pathClosed, p27, upVectorData)

    if twist ~= 0 then
        return CFrame.fromAxisAngle(derivative, (math.rad(twist))) * upVector
    end

    return upVector
end

function PlayersEnteredIntroCutscene._getTransformed(self, ...)
    local args = { ... }

    if TransformFunction then
        local ok, result = pcall(function()
            return TransformFunction(unpack(args))
        end)

        if ok then
            return result
        end
    end

    local position, v13, upVector, _ = ...

    return CFrame.lookAt(position, position + v13, upVector)
end

function PlayersEnteredIntroCutscene._getTransformedRaw(self, ...)
    local args = { ... }

    if TransformFunction then
        local ok, result = pcall(function()
            return TransformFunction(unpack(args))
        end)

        if ok then
            return result
        end
    end

    local v14, v15, v16 = ...

    return v14, v15, v16
end

function PlayersEnteredIntroCutscene._generatePointData(self)
    local pointData = {
        points = {}
    }
    local UpVector = Vector3.new(0, 1, 0)

    for i = 1, NumPoints do
        local v17 = i / NumPoints
        local Position = self.Spline:CalculatePositionRelativeToLength(v17)
        local Derivative = self.Spline:CalculateDerivativeRelativeToLength(v17)
        local upVector = UpVector

        UpVector = CFrame.lookAt(Position, Position + Derivative, UpVector).UpVector
        pointData.points[i] = {
            upVector = upVector,
            pos = Position,
            dir = Derivative,
            t = v17
        }
    end

    pointData.LoopAngleDiff = math.acos(UpVector.Y) / 3.141592653589793 * 180 * (if UpVector:Dot(pointData.points[#pointData.points].dir:Cross(Vector3.new(0, 1, 0))) < 0 then -1 else 1)
    self.PointData = pointData
end

return PlayersEnteredIntroCutscene
