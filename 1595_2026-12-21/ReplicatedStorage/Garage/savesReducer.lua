local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GamepassSystem = require(ReplicatedStorage.Gamepass.GamepassSystem)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local Rodux = require(ReplicatedStorage.Rodux)
local GarageConsts = require(ReplicatedStorage.Garage.GarageConsts)
local GarageUtils = require(ReplicatedStorage.Garage.GarageUtils)

return Rodux.createReducer({}, {
    setSaveSlot = function(state, action)
        assert(action.name, "missing slot name")
        assert(action.equipped, "missing slot equipped")

        local t1 = {}

        for key, value in pairs(state) do
            t1[key] = value
        end

        local name = action.name
        local equipped = action.equipped
        local num = tonumber(name:match("%d+"))
        local v1 = GamepassSystem.DoesPlayerOwn(GamepassUtils.EnumGamepass.VIP)

        if GarageUtils.getIsSaveSlotValid(num, v1) then
            t1[name] = equipped
        end

        local slotSaveRemote = ReplicatedStorage:FindFirstChild(GarageConsts.SLOT_SAVE_REMOTE_NAME)

        if slotSaveRemote then
            slotSaveRemote:FireServer(name)
        end

        return t1
    end,
    deleteSaveSlot = function(state, action)
        assert(action.name, "missing slot name")

        local t2 = {}

        for key, value in pairs(state) do
            t2[key] = value
        end

        t2[action.name] = nil

        local slotDeleteRemote = ReplicatedStorage:FindFirstChild(GarageConsts.SLOT_DELETE_REMOTE_NAME)

        if slotDeleteRemote then
            slotDeleteRemote:FireServer(action.name)
        end

        return t2
    end,
    loadSaveSlot = function(state, action)
        assert(action.name, "missing slot name")

        local slotLoadRemote = ReplicatedStorage:FindFirstChild(GarageConsts.SLOT_LOAD_REMOTE_NAME)

        if slotLoadRemote then
            slotLoadRemote:FireServer(action.name)
        end

        return state
    end,
    setSavesRaw = function(_, action)
        assert(action.saves ~= nil, "missing saves table")

        return action.saves
    end
})
