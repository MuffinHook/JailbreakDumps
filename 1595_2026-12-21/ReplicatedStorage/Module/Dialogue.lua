local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Signal = require(ReplicatedStorage.Std.Signal)
local Maid = require(ReplicatedStorage.Std.Maid)
local Timeline = require(ReplicatedStorage.Module.Timeline)
local Dialogue = {}

Dialogue.__index = Dialogue

function Dialogue.new()
    local self = {}

    setmetatable(self, Dialogue)
    self.Maid = Maid.new()
    self.OnMessage = Signal.new()
    self.ListEventUnconnected = {}
    self.MapEventSignal = {}
    self.Speed = 1

    return self
end

function Dialogue.Run(self)
    local timeline = Timeline.new(self.Seqs)

    if not self.BornAt then
        self.BornAt = workspace:GetServerTimeNow()
    end

    local lastTime = 0

    self.Maid:GiveTask(RunService.Heartbeat:Connect(function()
        local ServerTimeNow = workspace:GetServerTimeNow()

        if ServerTimeNow - lastTime > 0.5 then
            lastTime = ServerTimeNow

            if timeline:Update(self.Speed * (ServerTimeNow - self.BornAt)) then
                timeline = nil
                self:Destroy()
            end
        end
    end))
end

function Dialogue.SetBornAt(self: table, bornAt: number)
    self.BornAt = bornAt
end

function Dialogue.SetSpeed(self: table, speed: number)
    self.Speed = speed
end

function Dialogue.LoadData(self, data)
    assert(self.Data == nil)
    self.Data = data

    local seqs = {}

    for _, value in ipairs(data) do
        assert(value.Duration ~= nil)

        local seq = {
            function(p6)
                if p6 == 0 then
                    self.OnMessage:Fire(value)

                    if value.Events ~= nil then
                        for _, event in ipairs(value.Events) do
                            if self.MapEventSignal[event] == nil then
                                error(("Missing signal for event: %s"):format(event))
                            end

                            self.MapEventSignal[event]:Fire(value)
                        end
                    end
                end
            end,
            value.Duration
        }

        table.insert(seqs, seq)

        if value.Events ~= nil then
            for _, event in ipairs(value.Events) do
                if self.MapEventSignal[event] ~= nil then
                    error(("There already exists an event named: %s"):format(event))
                end

                local signal = Signal.new()

                self.MapEventSignal[event] = signal
                self.Maid:GiveTask(signal)
                table.insert(self.ListEventUnconnected, event)
            end
        end
    end

    self.Seqs = seqs
end

function Dialogue.Connect(self, event, callback)
    for i = #self.ListEventUnconnected, 1, -1 do
        if self.ListEventUnconnected[i] == event then
            table.remove(self.ListEventUnconnected, i)
            break
        end
    end

    if self.MapEventSignal[event] == nil then
        error(("No signal exists for event: %s"):format(event))
    end

    self.MapEventSignal[event]:Connect(callback)
end

function Dialogue.VerifyAllConnected(self)
    if #self.ListEventUnconnected > 0 then
        error(("Not all events are unconnected... remaining: %s"):format(table.concat(self.ListEventUnconnected, ", ")))
    end
end

function Dialogue.Destroy(self)
    self.MapEventSignal = nil
    self.Maid:Destroy()
    self.Maid = nil
    setmetatable(self, nil)
end

return Dialogue
