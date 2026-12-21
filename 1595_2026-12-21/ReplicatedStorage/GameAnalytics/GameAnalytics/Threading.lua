local Threading = {
    _canSafelyClose = true,
    _endThread = false,
    _isRunning = false,
    _scheduledBlock = nil,
    _hasScheduledBlockRun = true,
    _blocks = {}
}
local Logger = require(script.Parent.Logger)
local RunService = game:GetService("RunService")

local function getScheduledBlock()
    local now = tick()

    if not Threading._hasScheduledBlockRun
        and Threading._scheduledBlock ~= nil
        and Threading._scheduledBlock.deadline <= now then
        Threading._hasScheduledBlockRun = true

        return Threading._scheduledBlock
    end

    return nil
end

local function run()
    task.spawn(function()
        Logger:d("Starting GA thread")

        while not Threading._endThread do
            Threading._canSafelyClose = false

            if #Threading._blocks ~= 0 then
                for _, block in pairs(Threading._blocks) do
                    local block2 = block.block
                    local ok, result = pcall(block2)

                    if not ok then
                        Logger:e(result)
                    end
                end

                Threading._blocks = {}
            end

            local now = tick()
            local _scheduledBlock

            if not Threading._hasScheduledBlockRun
                and Threading._scheduledBlock ~= nil
                and Threading._scheduledBlock.deadline <= now then
                Threading._hasScheduledBlockRun = true
                _scheduledBlock = Threading._scheduledBlock
            else
                _scheduledBlock = nil
            end

            if _scheduledBlock ~= nil then
                local block = _scheduledBlock.block
                local ok, result = pcall(block)

                if not ok then
                    Logger:e(result)
                end
            end

            Threading._canSafelyClose = true
            task.wait(1)
        end

        Logger:d("GA thread stopped")
    end)
    game:BindToClose(function()
        if RunService:IsStudio() then
            return
        end

        task.wait(1)

        if not Threading._canSafelyClose then
            repeat
                task.wait()
            until Threading._canSafelyClose
        end

        task.wait(3)
    end)
end

function Threading.scheduleTimer(self, p2, block)
    if self._endThread then
        return
    end

    if not self._isRunning then
        self._isRunning = true
        run()
    end

    local scheduledBlock = {
        block = block,
        deadline = tick() + p2
    }

    if self._hasScheduledBlockRun then
        self._scheduledBlock = scheduledBlock
        self._hasScheduledBlockRun = false
    end
end

function Threading.performTaskOnGAThread(self, block)
    if self._endThread then
        return
    end

    if not self._isRunning then
        self._isRunning = true
        run()
    end

    self._blocks[#self._blocks + 1] = {
        block = block
    }
end

function Threading.stopThread(self)
    self._endThread = true
end

return Threading
