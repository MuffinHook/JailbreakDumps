local RunService = game:GetService("RunService")
local Animation = {}

Animation.__index = Animation

function Animation.new(p1)
    local self = setmetatable({}, Animation)

    assert(p1.Duration)

    local Duration = p1.Duration

    self.OnUpdate = p1.OnUpdate
    self.OnComplete = p1.OnComplete
    self.OnCancel = p1.OnCancel

    local startTime = tick()

    self.Event = RunService.Heartbeat:Connect(function(dt)
        local elapsed = tick() - startTime
        local v1 = Duration <= elapsed

        if v1 then
            elapsed = Duration
        end

        if self.OnUpdate then
            local alpha = elapsed / Duration

            if alpha ~= alpha then
                alpha = 1
            end

            self.OnUpdate(dt, elapsed, alpha)
        end

        if v1 then
            self.Event:Disconnect()
            self.Event = nil

            if self.OnComplete then
                self.OnComplete()
            end
        end
    end)

    return self
end

function Animation:Destroy()
    if not self.Event then
        return false
    end

    self.Event:Disconnect()
    self.Event = nil

    if self.OnCancel then
        self.OnCancel()
    end

    return true
end

return Animation
