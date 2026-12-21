local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local Maid = require(ReplicatedStorage.Std.Maid)
local Binder = require(ReplicatedStorage.Std.Binder)
local Promise = require(ReplicatedStorage.Std.Promise)
local Audio = require(ReplicatedStorage.Std.Audio)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local Board = require(ReplicatedStorage.RaceTrack.UI.Board)
local TrackService = require(ReplicatedStorage.RaceTrack.TrackService)

RxInstanceUtils.waitForChild(ReplicatedStorage, "RaceTrackScreenText"):andThen(function(remote)
    local v1

    remote.OnClientEvent:Connect(function(p1)
        TrackService.updateScreenText(p1)
        Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6874682609, {
            Volume = 0.8
        })

        if v1 then
            v1:cancel()
            v1 = nil
        end

        v1 = Promise.delay(3):andThen(function()
            TrackService.updateScreenText("")
        end)
    end)
end)

local Board2 = Roact.PureComponent:extend("Board")

function Board2.init(self)
    self._maid = Maid.new()
end

function Board2._fetch(self)
    self:setState({
        numEntries = #self.props.dataFolder:GetChildren()
    })
end

function Board2.didMount(self)
    self:_fetch()
    self._maid:GiveTask(self.props.dataFolder.ChildAdded:Connect(function()
        self:_fetch()
    end))
    self._maid:GiveTask(self.props.dataFolder.ChildRemoved:Connect(function()
        self:_fetch()
    end))
end

function Board2.render(self)
    local entries = {}

    for _, child in ipairs(self.props.dataFolder:GetChildren()) do
        local Time = child:GetAttribute("Time")

        assert(typeof(Time) == "number", "time was not a number")

        local v2 = math.floor(Time % 3600000 / 60000)
        local v3 = math.floor(Time % 60000 / 1000)
        local v4 = math.floor(Time % 1000)

        table.insert(entries, {
            name = child.Value,
            userId = tonumber(child.Name),
            time = Time,
            message = ("%d:%02d.%03d"):format(v2, v3, v4)
        })
    end

    table.sort(entries, function(a, b)
        return a.time < b.time
    end)

    return createElement("SurfaceGui", {
        ResetOnSpawn = false,
        PixelsPerStud = 80,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
        Adornee = self.props.adornee
    }, {
        Board = createElement(Board, {
            entries = entries
        })
    })
end

function Board2.willUnmount(self)
    self._maid:DoCleaning()
end

local RaceTrackBoard = {}

RaceTrackBoard.__index = RaceTrackBoard

function RaceTrackBoard.new(p7)
    local self = {}

    setmetatable(self, RaceTrackBoard)
    self._maid = Maid.new()
    self._maid:GiveTask(RxInstanceUtils.observeOneChildNamed(p7.Parent.Parent, "Data", function(dataFolder, maid)
        local BoardGui = Roact.mount(
            createElement(Board2, {
                adornee = p7,
                dataFolder = dataFolder
            }),
            Players.LocalPlayer.PlayerGui,
            "BoardGui"
        )

        maid:GiveTask(function()
            Roact.unmount(BoardGui)
        end)
    end))

    return self
end

function RaceTrackBoard.Destroy(self)
    self._maid:Destroy()
end

Binder.new("RaceTrackBoard", RaceTrackBoard):Start()
