local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Argument = require(script.Parent.Argument)
local v1 = RunService:IsServer()
local Command = {}

Command.__index = Command

function Command.new(p1)
    local self = {
        Response = nil,
        Dispatcher = p1.Dispatcher,
        Cmdr = p1.Dispatcher.Cmdr,
        Name = p1.CommandObject.Name,
        RawText = p1.Text,
        Object = p1.CommandObject,
        Group = p1.CommandObject.Group,
        State = {},
        Aliases = p1.CommandObject.Aliases,
        Alias = p1.Alias,
        Description = p1.CommandObject.Description,
        Executor = p1.Executor,
        ArgumentDefinitions = p1.CommandObject.Args,
        RawArguments = p1.Arguments,
        Arguments = {},
        Data = p1.Data,
        Guards = p1.Guards
    }

    setmetatable(self, Command)

    return self
end

function Command.Parse(self, p3)
    local v2 = false

    for i, argumentDefinition in ipairs(self.ArgumentDefinitions) do
        if type(argumentDefinition) == "function" then
            argumentDefinition = argumentDefinition(self)

            if argumentDefinition == nil then
                break
            end
        end

        local v3 = argumentDefinition.Default == nil and argumentDefinition.Optional ~= true

        if v3 and v2 then
            error(("[Cmdr] Command %q: Required arguments cannot occur after optional arguments."):format(self.Name))
        elseif not v3 then
            v2 = true
        end

        if self.RawArguments[i] == nil and v3 and p3 ~= true then
            return false, ("Required argument #%d %s is missing."):format(i, argumentDefinition.Name)
        end

        if self.RawArguments[i] or p3 then
            self.Arguments[i] = Argument.new(self, argumentDefinition, self.RawArguments[i] or "")
        end
    end

    return true
end

function Command.Validate(self, p5)
    self._Validated = true

    local v4 = ""
    local v5 = true

    for key, argument in pairs(self.Arguments) do
        local v6, v7 = argument:Validate(p5)

        if not v6 then
            v5 = false
            v4 = ("%s; #%d %s: %s"):format(v4, key, argument.Name, v7 or "error")
        end
    end

    return v5, v4:sub(3)
end

function Command.GetLastArgument(self)
    for i = #self.Arguments, 1, -1 do
        if self.Arguments[i].RawValue then
            return self.Arguments[i]
        end
    end
end

function Command.GatherArgumentValues(self)
    local t1 = {}

    for i = 1, #self.ArgumentDefinitions do
        local argument = self.Arguments[i]

        if argument then
            t1[i] = argument:GetValue()
        elseif type(self.ArgumentDefinitions[i]) == "table" then
            t1[i] = self.ArgumentDefinitions[i].Default
        end
    end

    return t1, #self.ArgumentDefinitions
end

function Command.Run(self)
    if self._Validated == nil then
        error("[Cmdr] Must validate a command before running.")
    end

    local v8 = self.Dispatcher:RunHooks("BeforeRun", self)

    if v8 then
        return v8
    end

    local v9 = self.Dispatcher:RunGuards(self)

    if v9 then
        return v9
    end

    if not v1 and self.Object.Data and self.Data == nil then
        local v11, v12 = self:GatherArgumentValues()

        self.Data = self.Object.Data(self, unpack(v11, 1, v12))
    end

    if not v1 and self.Object.ClientRun then
        local v13, v14 = self:GatherArgumentValues()

        self.Response = self.Object.ClientRun(self, unpack(v13, 1, v14))
    end

    if self.Response == nil then
        if self.Object.Run then
            local v15, v16 = self:GatherArgumentValues()

            self.Response = self.Object.Run(self, unpack(v15, 1, v16))
        elseif v1 then
            if self.Object.ClientRun then
                warn(`[Cmdr] {self.Name} command fell back to the server because ClientRun returned nil, but there is no server implementation! Either return a string from ClientRun, or create a server implementation for this command.`)
            else
                warn(`[Cmdr] {self.Name} command has no implementation!`)
            end

            self.Response = "No implementation."
        else
            self.Response = self.Dispatcher:Send(self.RawText, self.Data)
        end
    end

    local v10 = self.Dispatcher:RunHooks("AfterRun", self)

    if v10 then
        return v10
    end

    return self.Response
end

function Command.GetArgument(self, p10)
    return self.Arguments[p10]
end

function Command.GetData(self)
    if self.Data then
        return self.Data
    end

    if self.Object.Data and not v1 then
        self.Data = self.Object.Data(self)
    end

    return self.Data
end

function Command.SendEvent(self, player, p13, ...)
    assert(typeof(player) == "Instance" and player:IsA("Player"), "[Cmdr] Argument #1 must be a Player")
    assert(type(p13) == "string", "[Cmdr] Argument #2 must be a string")

    if v1 then
        self.Dispatcher.Cmdr.RemoteEvent:FireClient(player, p13, ...)
    elseif self.Dispatcher.Cmdr.Events[p13] then
        assert(
            player == Players.LocalPlayer,
            "[Cmdr] Event messages can only be sent to the local player on the client."
        )
        self.Dispatcher.Cmdr.Events[p13](...)
    end
end

function Command.BroadcastEvent(self, ...)
    if not v1 then
        error("[Cmdr] Can't broadcast event messages from the client.", 2)
    end

    self.Dispatcher.Cmdr.RemoteEvent:FireAllClients(...)
end

function Command.Reply(self, ...)
    return self:SendEvent(self.Executor, "AddLine", ...)
end

function Command.GetStore(self, ...)
    return self.Dispatcher.Cmdr.Registry:GetStore(...)
end

function Command.HasImplementation(self)
    if RunService:IsClient() and self.Object.ClientRun or self.Object.Run then
        return true
    end

    return false
end

return Command
