local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local Players = game:GetService("Players")
local Util = require(script.Parent.Util)
local Command = require(script.Parent.Command)
local v1 = false
local Dispatcher = {
    Cmdr = nil,
    Registry = nil,
    Evaluate = function(dispatcher: table, text: string, p1, p2: boolean?, data)
        if RunService:IsClient() == true and p1 ~= Players.LocalPlayer then
            error("[Cmdr] Can't evaluate a command that isn't sent by the local player.")
        end

        local v2 = Util.SplitString(text)
        local alias = table.remove(v2, 1)
        local Command2 = dispatcher.Registry:GetCommand(alias)

        if not Command2 then
            return false, ("%q is not a valid command name. Use the help command to see all available commands."):format((tostring(alias)))
        end

        local arguments = Util.MashExcessArguments(v2, #Command2.Args)
        local command = Command.new({
            Dispatcher = dispatcher,
            Text = text,
            CommandObject = Command2,
            Alias = alias,
            Executor = p1,
            Arguments = arguments,
            Data = data
        })
        local v3, v4 = command:Parse(p2)

        if v3 then
            return command
        end

        return false, v4
    end,
    EvaluateAndRun = function(self: table, p4: string, p5, p6: table?)
        p5 = p5 or Players.LocalPlayer
        p6 = p6 or {}

        if RunService:IsClient() and p6.IsHuman then
            self:PushHistory(p4)
        end

        local v5, v7 = self:Evaluate(p4, p5, nil, p6.Data)

        if not v5 then
            return v7
        end

        local v6, v8 = xpcall(function()
            local v9, v10 = v5:Validate(true)

            if not v9 then
                return v10
            end

            return v5:Run() or "Command executed."
        end, function(p7)
            return debug.traceback((tostring(p7)))
        end)

        if not v6 then
            warn((`[Cmdr] Error occurred while evaluating command string %q\n{tostring(v8)}`):format(p4))
        end

        return v6 and v8 or "An error occurred while running this command. Check the console for more information."
    end,
    Send = function(self: table, p9: string, data)
        if RunService:IsClient() == false then
            error("[Cmdr] Dispatcher:Send can only be called from the client.")
        end

        return self.Cmdr.RemoteFunction:InvokeServer(p9, {
            Data = data
        })
    end,
    Run = function(self, ...)
        if not Players.LocalPlayer then
            error("[Cmdr] Dispatcher:Run can only be called from the client.")
        end

        local args = { ... }
        local arg = args[1]

        for i = 2, #args do
            arg ..= " " .. tostring(args[i])
        end

        local v11, v13 = self:Evaluate(arg, Players.LocalPlayer)

        if not v11 then
            error(v13)
        end

        local v12, v14 = v11:Validate(true)

        if not v12 then
            error(v14)
        end

        return v11:Run()
    end,
    RunGuards = function(_, p12, ...)
        local Guards = p12.Object.Guards

        if Guards == nil then
            return
        end

        local guardsType = typeof(Guards)

        assert(guardsType == "table", `expected a table for Command.Guards, got {guardsType}`)

        for _, guard in pairs(Guards) do
            local guardType = typeof(guard)

            assert(guardType == "function", `expected a function for a value in Command.Guards, got {guardType}`)

            local v15 = guard(p12, ...)

            if v15 ~= nil then
                return (tostring(v15))
            end
        end
    end,
    RunHooks = function(self: table, p14: string, context, ...)
        if not self.Registry.Hooks[p14] then
            error(("[Cmdr] Invalid hook name: %q"):format(p14), 2)
        end

        if p14 == "BeforeRun"
            and #self.Registry.Hooks[p14] == 0
            and context.Group ~= "DefaultUtil"
            and context.Group ~= "UserAlias"
            and context:HasImplementation() then
            if RunService:IsStudio() then
                if v1 == false then
                    context:Reply(
                        (if RunService:IsServer() then "<Server>" else "<Client>") .. " Commands will not run in-game if no BeforeRun hook is configured. Learn more: https://eryn.io/Cmdr/guide/Hooks.html",
                        Color3.fromRGB(255, 228, 26)
                    )
                    v1 = true
                end
            else
                return "Command blocked for security as no BeforeRun hook is configured."
            end
        end

        for _, value in ipairs(self.Registry.Hooks[p14]) do
            local v16 = value.callback(context, ...)

            if v16 ~= nil then
                return (tostring(v16))
            end
        end
    end,
    PushHistory = function(self: table, p16: string)
        assert(RunService:IsClient(), "[Cmdr] PushHistory may only be used from the client.")

        local History = self:GetHistory()

        if Util.TrimString(p16) == "" or p16 == History[#History] then
            return
        end

        History[#History + 1] = p16
        TeleportService:SetTeleportSetting("CmdrCommandHistory", History)
    end,
    GetHistory = function(_)
        assert(RunService:IsClient(), "[Cmdr] GetHistory may only be used from the client.")

        return TeleportService:GetTeleportSetting("CmdrCommandHistory") or {}
    end
}

return function(cmdr)
    Dispatcher.Cmdr = cmdr
    Dispatcher.Registry = cmdr.Registry

    return Dispatcher
end
