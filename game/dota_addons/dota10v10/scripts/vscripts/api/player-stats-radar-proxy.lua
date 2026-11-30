local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local ____api_2Dhtml_2Dproxy = require("api.api-html-proxy")
local ApiHtmlProxy = ____api_2Dhtml_2Dproxy.ApiHtmlProxy
local PLAYER_STATS_RADAR_PATTERN = "/player/:steamId/stats/radar"
local PROXY_PLAYER_STATS_RADAR_PATH = "/proxy/player-stats-radar"
--- 把近期表现的读取转成 /proxy/player-stats-radar，路径里的 steamId 改走 query
____exports.PlayerStatsRadarProxy = __TS__Class()
local PlayerStatsRadarProxy = ____exports.PlayerStatsRadarProxy
PlayerStatsRadarProxy.name = "PlayerStatsRadarProxy"
function PlayerStatsRadarProxy.prototype.____constructor(self)
end
function PlayerStatsRadarProxy.Register(self)
    ApiClient:RegisterProxyHandler(PLAYER_STATS_RADAR_PATTERN, ____exports.PlayerStatsRadarProxy.Handle)
end
function PlayerStatsRadarProxy.Handle(self, target, _apiParameter, pathParams, callbackFunc)
    local steamId = pathParams.steamId
    ApiHtmlProxy:Send(
        target,
        PROXY_PLAYER_STATS_RADAR_PATH,
        {steamId = steamId},
        function(____, data)
            callbackFunc(nil, {StatusCode = 200, Body = data})
        end,
        function(____, reason)
            print((("[PlayerStatsRadarProxy] steamId=" .. steamId) .. " proxy failed: ") .. reason)
            callbackFunc(nil, {StatusCode = 0, Body = ""})
        end
    )
end
return ____exports
