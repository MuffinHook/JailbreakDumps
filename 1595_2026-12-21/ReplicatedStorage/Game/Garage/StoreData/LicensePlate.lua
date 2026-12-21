game:GetService("ReplicatedStorage")
local items = {}

function GetItemByName(name)
    return {
        Name = name
    }
end

return {
    Items = items,
    GetItemByName = GetItemByName
}
