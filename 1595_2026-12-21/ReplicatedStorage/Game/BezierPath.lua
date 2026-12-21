local function CubicBezierCurve(p1, p2, p3, p4, p5)
    local v1 = 1 - p1

    return v1 * v1 * v1 * p2 + 3 * v1 * v1 * p1 * p3 + 3 * v1 * p1 * p1 * p4 + p1 * p1 * p1 * p5
end

local function DCubicBezierCurve(p6, p7, p8, p9, p10)
    local v2 = 1 - p6

    return 3 * v2 * v2 * (p8 - p7) + 6 * v2 * p6 * (p9 - p8) + 3 * p6 * p6 * (p10 - p9)
end

local function ApproximateVectorCubicBezierCurveLength(count, point, p11, p12, point2)
    local total = 0

    for i = 1, count do
        local v3 = (i - 1) / count
        local v4 = 1 - v3

        total += (3 * v4 * v4 * (p11 - point) + 6 * v4 * v3 * (p12 - p11) + 3 * v3 * v3 * (point2 - p12)).Magnitude / count
    end

    return total
end

local BezierPath = {}

BezierPath.__index = BezierPath

function BezierPath.new()
    local self = setmetatable({}, BezierPath)

    self.Points = nil
    self.NumPoints = nil
    self.LastIndex = nil
    self.OffsetStart = 0
    self.OffsetEnd = 0
    self.t = 0
    self.lengthCache = {}

    return self
end

function BezierPath:SetNodeOffset(offsetStart, offsetEnd)
    assert(offsetStart)
    assert(offsetEnd)
    self.OffsetStart = offsetStart
    self.OffsetEnd = offsetEnd
end

function BezierPath:SetPoints(points)
    self.Points = points
    self.NumPoints = #points
    self:_recomputeLengthCache()
end

function BezierPath:_recomputeLengthCache()
    for i = 1, self.NumPoints do
        local Point = self:GetPoint(i)
        local Point2 = self:GetPoint(i + 1)
        local distance = (Point2 - Point).Magnitude
        local v5 = Point + (Point2 - self:GetPoint(i - 1)).Unit * distance / 3
        local v6 = Point2 - (self:GetPoint(i + 2) - Point).Unit * distance / 3

        self.lengthCache[i] = ApproximateVectorCubicBezierCurveLength(10000, Point, v5, v6, Point2)
    end
end

function BezierPath:GetPoint(p17)
    return self.Points[(p17 - 1) % self.NumPoints + 1]
end

function BezierPath:ApproximateLength(count)
    local total = 0
    local NumPoints = self.NumPoints
    local OffsetEnd = self.OffsetEnd

    for i = NumPoints + 1, NumPoints - OffsetEnd do
        local Point = self:GetPoint(i)
        local Point2 = self:GetPoint(i + 1)
        local distance = (Point2 - Point).Magnitude
        local v7 = Point + (Point2 - self:GetPoint(i - 1)).Unit * distance / 3
        local v8 = Point2 - (self:GetPoint(i + 2) - Point).Unit * distance / 3

        total += ApproximateVectorCubicBezierCurveLength(count, Point, v7, v8, Point2)
    end

    return total
end

function BezierPath:Step(p20)
    local t1 = self.t
    local v9 = t1 * (self.NumPoints - self.OffsetStart - self.OffsetEnd) + self.OffsetStart
    local v10 = v9 % 1
    local lastIndex = math.floor(v9) + 1
    local _p0, _c0, _c1, _p1

    if self.LastIndex == lastIndex then
        _p0 = self._p0
        _c0 = self._c0
        _c1 = self._c1
        _p1 = self._p1
    else
        _p0 = self:GetPoint(lastIndex)
        _p1 = self:GetPoint(lastIndex + 1)

        local distance = (_p1 - _p0).Magnitude

        _c0 = _p0 + (_p1 - self:GetPoint(lastIndex - 1)).Unit * distance / 3
        _c1 = _p1 - (self:GetPoint(lastIndex + 2) - _p0).Unit * distance / 3
        self._p0 = _p0
        self._c0 = _c0
        self._c1 = _c1
        self._p1 = _p1
    end

    self.LastIndex = lastIndex

    local v11 = 1 - v10
    local v12 = 3 * v11 * v11 * (_c0 - _p0) + 6 * v11 * v10 * (_c1 - _c0) + 3 * v10 * v10 * (_p1 - _c1)
    local Magnitude = v12.Magnitude
    local v13 = 1 - v10
    local v14 = v13 * v13 * v13 * _p0 + 3 * v13 * v13 * v10 * _c0 + 3 * v13 * v10 * v10 * _c1 + v10 * v10 * v10 * _p1

    if Magnitude > 0 then
        self.t = t1 + p20 / Magnitude / (self.NumPoints - self.OffsetStart - self.OffsetEnd)
    end

    return v14, v12
end

function BezierPath:GetWorldPositionAt(p22)
    local v15 = 1 + self.OffsetStart
    local v16, Point, Point2, v21, v22

    while true do
        Point = self:GetPoint(v15)
        Point2 = self:GetPoint(v15 + 1)

        local distance = (Point2 - Point).Magnitude

        v21 = Point + (Point2 - self:GetPoint(v15 - 1)).Unit * distance / 3
        v22 = Point2 - (self:GetPoint(v15 + 2) - Point).Unit * distance / 3
        v16 = self.lengthCache[(v15 - 1) % self.NumPoints + 1]
            or ApproximateVectorCubicBezierCurveLength(10000, Point, v21, v22, Point2)

        if p22 < v16 then
            break
        end

        p22 -= v16
        v15 += 1
    end

    local v17 = p22 / v16
    local v18 = 1 - v17
    local v19 = v18 * v18 * v18 * Point + 3 * v18 * v18 * v17 * v21 + 3 * v18 * v17 * v17 * v22 + v17 * v17 * v17 * Point2
    local v20 = 1 - v17

    return v19, 3 * v20 * v20 * (v21 - Point) + 6 * v20 * v17 * (v22 - v21) + 3 * v17 * v17 * (Point2 - v22)
end

function BezierPath:Reset()
    self.t = 0
    self._p0 = nil
    self._c0 = nil
    self._c1 = nil
    self._p1 = nil
    self.LastIndex = nil
end

return BezierPath
