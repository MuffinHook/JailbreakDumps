local ContractConsts = require(script.Parent.ContractConsts)
local CollectionService = game:GetService("CollectionService")
local ContractUtils = {}

local function validateObj(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, "Contract"))
end

function ContractUtils.canReroll(obj, hasVIP)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, "Contract"))
    assert(typeof(hasVIP) == "boolean", "Incorrect hasVIP passed")

    return (if hasVIP then 2 else 1) > ContractUtils.getNumTimesRerolled(obj)
end

function ContractUtils.getNumTimesRerolled(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, "Contract"))

    local rerolledValue = obj:FindFirstChild(ContractConsts.REROLLED_VALUE_NAME)

    return if rerolledValue then rerolledValue.Value else nil
end

function ContractUtils.getNumTimesRerolledObject(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, "Contract"))

    return obj:FindFirstChild(ContractConsts.REROLLED_VALUE_NAME) or nil
end

function ContractUtils.setNumTimesRerolled(obj, value: number)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, "Contract"))

    local rerolledValue = obj:FindFirstChild(ContractConsts.REROLLED_VALUE_NAME)

    if not rerolledValue then
        rerolledValue = Instance.new("NumberValue")
        rerolledValue.Name = ContractConsts.REROLLED_VALUE_NAME
        rerolledValue.Parent = obj
    end

    rerolledValue.Value = value

    return true
end

function ContractUtils.getQuantizedBlock(duration: number, unixTimestamp: number?)
    assert(typeof(duration) == "number", "Duration must be a number")
    unixTimestamp = unixTimestamp or 0

    if not unixTimestamp then
        return
    end

    return math.ceil((workspace:GetServerTimeNow() - unixTimestamp) / duration) * duration + unixTimestamp
end

function ContractUtils.getNextDeadline()
    local _ = {
        year = 2023,
        month = 7,
        day = 31,
        hour = 13
    }
    local UnixTimestamp = DateTime.fromUniversalTime(2023, 7, 31, 17).UnixTimestamp

    return ContractUtils.getQuantizedBlock(ContractConsts.REFRESH_DURATION, UnixTimestamp)
end

return ContractUtils
