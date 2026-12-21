local Maid = require(script.Parent.Maid)
local BaseObject = {}

BaseObject.ClassName = "BaseObject"
BaseObject.__index = BaseObject

function BaseObject.new(obj)
    local self = setmetatable({}, BaseObject)

    self.maid = Maid.new()
    self.obj = obj

    return self
end

function BaseObject:Destroy()
    self.maid:DoCleaning()
    setmetatable(self, nil)
end

return BaseObject
