local TransportJetService = {}

function TransportJetService.init()
    require(script.Parent.TransportJetBinder):Start()
end

return TransportJetService
