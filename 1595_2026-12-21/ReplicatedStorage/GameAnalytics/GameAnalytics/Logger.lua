return {
    _infoLogEnabled = false,
    _infoLogAdvancedEnabled = false,
    _debugEnabled = game:GetService("RunService"):IsStudio(),
    setDebugLog = function(p1, debugEnabled)
        p1._debugEnabled = debugEnabled
    end,
    setInfoLog = function(p2, infoLogEnabled)
        p2._infoLogEnabled = infoLogEnabled
    end,
    setVerboseLog = function(p3, infoLogAdvancedEnabled)
        p3._infoLogAdvancedEnabled = infoLogAdvancedEnabled
    end,
    i = function(p4, p5)
        if not p4._infoLogEnabled then
            return
        end

        local v1 = "Info/GameAnalytics: " .. p5

        print(v1)
    end,
    w = function(_, p7)
        local v2 = "Warning/GameAnalytics: " .. p7

        warn(v2)
    end,
    e = function(_, p9)
        task.spawn(function()
            local v3 = "Error/GameAnalytics: " .. p9

            error(v3, 0)
        end)
    end,
    d = function(p10, p11)
        if not p10._debugEnabled then
            return
        end

        local v4 = "Debug/GameAnalytics: " .. p11

        print(v4)
    end,
    ii = function(p12, p13)
        if not p12._infoLogAdvancedEnabled then
            return
        end

        local v5 = "Verbose/GameAnalytics: " .. p13

        print(v5)
    end
}
