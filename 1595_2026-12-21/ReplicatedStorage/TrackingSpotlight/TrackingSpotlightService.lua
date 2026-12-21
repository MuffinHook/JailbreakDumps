local TrackingSpotlightBinder = require(script.Parent.TrackingSpotlightBinder)
local TrackingSpotlightService = {}

function TrackingSpotlightService.init()
    TrackingSpotlightBinder:Start()
end

return TrackingSpotlightService
