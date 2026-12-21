local Timeline = {}

Timeline.__index = Timeline

function Timeline.new(data)
    assert(data)

    local self = setmetatable({}, Timeline)

    self.Data = data
    self.Seqi = 1
    self.CumulativeSeqAge = 0
    data[1][1](0, 0)

    return self
end

function Timeline:Update(p2)
    local CumulativeSeqAge = self.CumulativeSeqAge
    local Data = self.Data
    local Seqi = self.Seqi

    if #Data < Seqi then
        return true
    end

    for i = Seqi, #Data do
        local v5 = Data[i]
        local v6 = v5[2]

        if p2 < CumulativeSeqAge then
            break
        end

        if Seqi < i then
            Data[i - 1][1](1, Data[i - 1][2])
            v5[1](0, 0)
            self.Seqi = i
            self.CumulativeSeqAge = CumulativeSeqAge
        end

        CumulativeSeqAge += v6
    end

    local Seqi2 = self.Seqi
    local v1 = Data[Seqi2]
    local v2 = v1[2]
    local v3 = CumulativeSeqAge - v2

    if v3 + v2 <= p2 then
        v1[1](1, v2)
        Seqi2 += 1
        self.Seqi = Seqi2

        return true
    end

    local v4 = (p2 - v3) / v2

    if v4 ~= 0 and v4 ~= 1 then
        v1[1](v4, p2 - v3)
    end

    return false
end

function Timeline:GetTotalLifespan()
    local total = 0

    for i = 1, #self.Data do
        total += self.Data[i][2]
    end

    return total
end

return Timeline
