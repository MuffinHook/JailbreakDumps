local RunService = game:GetService("RunService")
local Util = require(script.Parent.Util)
local Registry = {
    Cmdr = nil,
    TypeMethods = Util.MakeDictionary({
        "Transform",
        "Validate",
        "Autocomplete",
        "Parse",
        "DisplayName",
        "Listable",
        "ValidateOnce",
        "Prefixes",
        "Default",
        "ArgumentOperatorAliases"
    }),
    CommandMethods = Util.MakeDictionary({
        "Name",
        "Aliases",
        "AutoExec",
        "Description",
        "Args",
        "Run",
        "ClientRun",
        "Data",
        "Group",
        "Guards"
    }),
    CommandArgProps = Util.MakeDictionary({ "Name", "Type", "Description", "Optional", "Default" }),
    Types = {},
    TypeAliases = {},
    Commands = {},
    CommandsArray = {},
    Hooks = {
        BeforeRun = {},
        AfterRun = {}
    },
    Stores = setmetatable({}, {
        __index = function(t1, key)
            t1[key] = {}

            return t1[key]
        end
    }),
    AutoExecBuffer = {},
    RegisterType = function(self: table, name: string, p2)
        if not name or typeof(name) ~= "string" then
            error("[Cmdr] Invalid type name provided: nil")
        end

        if not name:find("^[%d%l]%w*$") then
            error(`[Cmdr] Invalid type name provided: \"{name}\", type names must be alphanumeric and start with a lower-case letter or a digit.`)
        end

        for key in pairs(p2) do
            if self.TypeMethods[key] == nil then
                error(`[Cmdr] Unknown key/method in type \"{name}\": {key}`)
            end
        end

        if self.Types[name] ~= nil then
            error(`[Cmdr] Type {name} has already been registered.`)
        end

        p2.Name = name
        p2.DisplayName = p2.DisplayName or name
        self.Types[name] = p2

        if p2.Prefixes then
            self:RegisterTypePrefix(name, p2.Prefixes)
        end
    end,
    RegisterTypePrefix = function(self: table, typeAliase: string, p4: string)
        if not self.TypeAliases[typeAliase] then
            self.TypeAliases[typeAliase] = typeAliase
        end

        self.TypeAliases[typeAliase] = ("%s %s"):format(self.TypeAliases[typeAliase], p4)
    end,
    RegisterTypeAlias = function(self: table, p6: string, typeAliase: string)
        assert(self.TypeAliases[p6] == nil, `[Cmdr] Type alias {typeAliase} already exists!`)
        self.TypeAliases[p6] = typeAliase
    end,
    RegisterTypesIn = function(self: table, parent)
        for _, child in pairs(parent:GetChildren()) do
            if child:IsA("ModuleScript") then
                child.Parent = self.Cmdr.ReplicatedRoot.Types
                require(child)(self)
            else
                self:RegisterTypesIn(child)
            end
        end
    end
}

Registry.RegisterHooksIn = Registry.RegisterTypesIn

function Registry.RegisterCommandObject(self, commandObject)
    for key in pairs(commandObject) do
        if self.CommandMethods[key] == nil then
            error(`[Cmdr] Unknown key/method in command \"{commandObject.Name or "unknown command"}\": {key}`)
        end
    end

    if commandObject.Args then
        for key, arg in pairs(commandObject.Args) do
            if type(arg) == "table" then
                for key2 in pairs(arg) do
                    if self.CommandArgProps[key2] == nil then
                        error(`[Cmdr] Unknown property in command \"{commandObject.Name or "unknown"}\" argument #{key}: {key2}`)
                    end
                end
            end
        end
    end

    if commandObject.AutoExec and RunService:IsClient() then
        table.insert(self.AutoExecBuffer, commandObject.AutoExec)
        self:FlushAutoExecBufferDeferred()
    end

    local command = self.Commands[commandObject.Name:lower()]

    if command and command.Aliases then
        for _, aliase in pairs(command.Aliases) do
            self.Commands[aliase:lower()] = nil
        end
    elseif not command then
        table.insert(self.CommandsArray, commandObject)
    end

    self.Commands[commandObject.Name:lower()] = commandObject

    if commandObject.Aliases then
        for _, aliase in pairs(commandObject.Aliases) do
            self.Commands[aliase:lower()] = commandObject
        end
    end
end

function Registry.RegisterCommand(self: table, child, p10, p11: ((...any) -> ...any)?)
    local commandObject = require(child)

    assert(
        typeof(commandObject) == "table",
        `[Cmdr] Invalid return value from command script \"{child.Name}\" (CommandDefinition expected, got {typeof(commandObject)})`
    )

    if p10 then
        assert(RunService:IsServer(), "[Cmdr] The commandServerScript parameter is not valid for client usage.")
        commandObject.Run = require(p10)
    end

    if p11 and not p11(commandObject) then
        return
    end

    self:RegisterCommandObject(commandObject)
    child.Parent = self.Cmdr.ReplicatedRoot.Commands
end

function Registry.RegisterCommandsIn(self: table, p13, p14: ((...any) -> ...any)?)
    local seen = {}
    local t2 = {}

    for _, child in pairs(p13:GetChildren()) do
        if child:IsA("ModuleScript") then
            if not child.Name:find("Server") then
                local v1 = p13:FindFirstChild(child.Name .. "Server")

                if v1 then
                    t2[v1] = true
                end

                self:RegisterCommand(child, v1, p14)
            else
                seen[child] = true
            end
        else
            self:RegisterCommandsIn(child, p14)
        end
    end

    for key in pairs(seen) do
        if not t2[key] then
            warn(`[Cmdr] Command script {key.Name} was skipped because it has 'Server' in its name, and has no equivalent shared script.`)
        end
    end
end

function Registry.RegisterDefaultCommands(self, defaultCommands)
    assert(RunService:IsServer(), "[Cmdr] RegisterDefaultCommands cannot be called from the client.")

    local Dictionary = if type(defaultCommands) == "table" then Util.MakeDictionary(defaultCommands) else nil

    self:RegisterCommandsIn(
        self.Cmdr.DefaultCommandsFolder,
        Dictionary ~= nil and function(p16)
            return Dictionary[p16.Group] or false
        end or defaultCommands
    )
end

function Registry.GetCommand(self: table, str: string)
    str = str or ""

    return self.Commands[str:lower()]
end

function Registry.GetCommands(self)
    return self.CommandsArray
end

function Registry.GetCommandNames(self)
    local commandNames = {}

    for _, value in pairs(self.CommandsArray) do
        table.insert(commandNames, value.Name)
    end

    return commandNames
end

Registry.GetCommandsAsStrings = Registry.GetCommandNames

function Registry.GetTypeNames(self)
    local typeNames = {}

    for key in pairs(self.Types) do
        table.insert(typeNames, key)
    end

    return typeNames
end

function Registry.GetType(self: table, name: string)
    return self.Types[name]
end

function Registry.GetTypeName(self: table, p23: string)
    return self.TypeAliases[p23] or p23
end

function Registry.RegisterHook(self: table, p25: string, callback: (...any) -> ...any, p26: number)
    if not self.Hooks[p25] then
        error(("[Cmdr] Invalid hook name: %q"):format(p25), 2)
    end

    table.insert(self.Hooks[p25], {
        callback = callback,
        priority = p26 or 0
    })
    table.sort(self.Hooks[p25], function(a, b)
        return a.priority < b.priority
    end)
end

Registry.AddHook = Registry.RegisterHook

function Registry.GetStore(self: table, p28: string)
    return self.Stores[p28]
end

function Registry.FlushAutoExecBufferDeferred(self)
    if not self.AutoExecFlushConnection then
        self.AutoExecFlushConnection = RunService.Heartbeat:Connect(function()
            self.AutoExecFlushConnection:Disconnect()
            self.AutoExecFlushConnection = nil
            self:FlushAutoExecBuffer()
        end)
    end
end

function Registry.FlushAutoExecBuffer(self)
    for _, value in ipairs(self.AutoExecBuffer) do
        for _, v2 in ipairs(value) do
            self.Cmdr.Dispatcher:EvaluateAndRun(v2)
        end
    end

    self.AutoExecBuffer = {}
end

return function(cmdr)
    Registry.Cmdr = cmdr

    return Registry
end
