local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)
local Promise = require(ReplicatedStorage.Std.Promise)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local RadioPlayer = require(script.Parent.RadioPlayer)
local RadioUtils = require(script.Parent.RadioUtils)
local RadioList = {}

RadioList.__index = RadioList

function RadioList.new(gui)
    assert(gui)

    local self = {}

    setmetatable(self, RadioList)
    self.Gui = gui
    self.Maid = Maid.new()
    self.OnRefreshRequested = Signal.new()
    self.Maid:GiveTask(self.OnRefreshRequested)
    self.ListItem = {}

    return self
end

function RadioList.Populate(self, p2)
    assert(p2)

    local ScrollingFrame = self.Gui.Container.Sidebar.ScrollingFrame

    self.Maid:GiveTask(ScrollingFrame.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        local AbsoluteContentSize = ScrollingFrame.UIListLayout.AbsoluteContentSize

        ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, AbsoluteContentSize.Y)
    end))

    for layoutOrder, song in ipairs(p2.Songs) do
        local clone = ScrollingFrame.ItemPreset:Clone()

        clone.Name = song.AssetId
        clone.Title.Text = song.Name or tostring(song.AssetId)

        if song.Name == nil then
            local v1

            v1 = Promise.resolve():andThen(function()
                return MarketplaceService:GetProductInfo(song.AssetId)
            end):andThen(function(p3)
                song.Name = tostring(p3.Name)
                clone.Title.Text = song.Name
            end):finally(function()
                if v1 then
                    v1:cancel()
                end
            end)
            self.Maid:GiveTask(function()
                if v1 then
                    v1:cancel()
                end
            end)
        end

        clone.Visible = true
        clone.Parent = ScrollingFrame
        clone.LayoutOrder = layoutOrder
        self.Maid:GiveTask(clone.Play.MouseButton1Down:Connect(function()
            local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

            RadioPlayer.PlayId(
                song.AssetId,
                nil,
                RadioPlayer.IsPlayingThirdPerson() or LocalVehiclePacket ~= nil and not LocalVehiclePacket.Passenger
            )
        end))
        clone.Delete.Visible = p2.Editable

        if p2.Editable then
            self.Maid:GiveTask(clone.Delete.MouseButton1Down:Connect(function()
                table.remove(p2.Songs, layoutOrder)
                self.OnRefreshRequested:Fire()
                RadioPlayer.OnPlaylistUpdated:Fire(p2)
            end))
        end

        self.Maid:GiveTask(clone)
        assert(#self.ListItem == layoutOrder - 1)
        table.insert(self.ListItem, clone)
    end

    if p2.Editable then
        ScrollingFrame.NewSong.LayoutOrder = #p2.Songs + 1
        self.Maid:GiveTask(ScrollingFrame.NewSong.Add.MouseButton1Down:Connect(function()
            if RadioPlayer.CurrentSound == nil then
                error("Attempted to add song when no song is playing!")
            end

            local CurrentSoundId = RadioPlayer.CurrentSoundId

            for _, song in ipairs(p2.Songs) do
                if song.AssetId == CurrentSoundId then
                    error("Attempted to add repeat song to playlist.")
                end
            end

            if not RadioUtils.CheckOrPromptStereoGamepass() then
                return false
            end

            table.insert(p2.Songs, {
                AssetId = CurrentSoundId
            })
            self.OnRefreshRequested:Fire()
            RadioPlayer.OnPlaylistUpdated:Fire(p2)
        end))
    end

    ScrollingFrame.NewSong.Visible = p2.Editable
end

function RadioList.Destroy(self)
    self.Maid:Destroy()
    self.Maid = nil
end

return RadioList
