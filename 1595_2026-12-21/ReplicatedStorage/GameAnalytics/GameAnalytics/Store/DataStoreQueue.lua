local DataStoreQueue = {}

DataStoreQueue.QR = true
DataStoreQueue.Queue = {}
DataStoreQueue.Process = 0

local t1 = {}

task.spawn(function()
    while DataStoreQueue.QR do
        task.wait()

        if #DataStoreQueue.Queue > 0 then
            local v1 = DataStoreQueue.Queue[1]

            table.remove(DataStoreQueue.Queue, 1)

            if not t1[v1.Key] then
                t1[v1.Key] = 0
            end

            DataStoreQueue.Process += 1

            local duration = v1.Delay + t1[v1.Key] - DateTime.now().UnixTimestamp

            if duration <= 0 then
                duration = 0
            end

            task.delay(duration, function()
                local success, v2, v3

                while true do
                    t1[v1.Key] = DateTime.now().UnixTimestamp

                    local Func = v1.Func

                    success, v2, v3 = pcall(Func)

                    if not success then
                        warn(v2)
                    end

                    if success then
                        if not v2 then
                            if not v1.Delay then
                                break
                            end

                            task.wait(v1.Delay)
                        else
                            break
                        end
                    else
                        if not v1.Delay then
                            break
                        end

                        task.wait(v1.Delay)

                        if success and v2 then
                            break
                        end
                    end
                end

                v1.Event:Fire(success, v2, v3)
                DataStoreQueue.Process -= 1
                t1[v1.Key] = DateTime.now().UnixTimestamp
            end)
        end
    end
end)

function DataStoreQueue.AddRequest(key, func, delay)
    local BindableEvent = Instance.new("BindableEvent")

    table.insert(DataStoreQueue.Queue, {
        Key = key,
        Delay = delay,
        Func = func,
        Event = BindableEvent
    })

    local v4, v5, v6 = BindableEvent.Event:Wait()

    return v4, v5, v6
end

function DataStoreQueue.RemoveKey(key)
    t1[key] = nil
end

return DataStoreQueue
