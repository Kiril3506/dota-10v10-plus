local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local baseUrls = {["local"] = "http://localhost:3001/api", direct = "https://api.windy10v10ai.com/api", ["cn-proxy"] = "https://1491237865-7au6o0ylxt.ap-guangzhou.tencentscf.com/api"}
____exports.ApiRoute = __TS__Class()
local ApiRoute = ____exports.ApiRoute
ApiRoute.name = "ApiRoute"
function ApiRoute.prototype.____constructor(self)
end
function ApiRoute.GetTarget(self)
    return self.target
end
function ApiRoute.SetTarget(self, target)
    self.target = target
end
function ApiRoute.GetBaseUrl(self, target)
    if target == nil then
        target = self.target
    end
    return baseUrls[target]
end
function ApiRoute.IsProxyCountry(self, country)
    return country == "CN"
end
function ApiRoute.ChooseTarget(self, directProbeAvailable, directCountry, cnProxyAvailable)
    if directProbeAvailable and not self:IsProxyCountry(directCountry) then
        return "direct"
    end
    if cnProxyAvailable then
        return "cn-proxy"
    end
    return "direct"
end
ApiRoute.target = "direct"
return ____exports
