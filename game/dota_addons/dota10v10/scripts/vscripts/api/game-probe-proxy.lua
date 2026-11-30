local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local ____api_2Dhtml_2Dproxy = require("api.api-html-proxy")
local ApiHtmlProxy = ____api_2Dhtml_2Dproxy.ApiHtmlProxy
local PROXY_GAME_PROBE_PATH = "/proxy/game-probe"
--- 把开局选路的探测转成 /proxy/game-probe，两个候选地址各自探自己那条
____exports.GameProbeProxy = __TS__Class()
local GameProbeProxy = ____exports.GameProbeProxy
GameProbeProxy.name = "GameProbeProxy"
function GameProbeProxy.prototype.____constructor(self)
end
function GameProbeProxy.Register(self)
    ApiClient:RegisterProxyHandler(ApiClient.PROBE_PATH, ____exports.GameProbeProxy.Handle)
end
function GameProbeProxy.Handle(self, target, apiParameter, _pathParams, callbackFunc)
    ApiHtmlProxy:Send(
        target,
        PROXY_GAME_PROBE_PATH,
        {},
        function(____, data)
            callbackFunc(nil, {StatusCode = 200, Body = data})
        end,
        function(____, reason)
            print((("[GameProbeProxy] " .. target) .. " probe failed: ") .. reason)
            callbackFunc(nil, {StatusCode = 0, Body = ""})
        end,
        apiParameter.timeoutSeconds
    )
end
return ____exports
