local HttpService = game:GetService("HttpService")

return function(registry)
    registry:RegisterType("json", {
        Validate = function(p1)
            local JSONDecode = HttpService.JSONDecode

            return pcall(JSONDecode, HttpService, p1)
        end,
        Parse = function(p2)
            return HttpService:JSONDecode(p2)
        end
    })
end
