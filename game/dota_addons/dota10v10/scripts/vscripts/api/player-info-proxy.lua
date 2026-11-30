local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local ____api_2Dhtml_2Dproxy = require("api.api-html-proxy")
local ApiHtmlProxy = ____api_2Dhtml_2Dproxy.ApiHtmlProxy
local PLAYER_INFO_PATTERN = "/player/:steamId/info"
local PROXY_PLAYER_INFO_PATH = "/proxy/player-info"
--- 把玩家信息刷新转成 /proxy/player-info，路径里的 steamId 改走 query
____exports.PlayerInfoProxy = __TS__Class()
local PlayerInfoProxy = ____exports.PlayerInfoProxy
PlayerInfoProxy.name = "PlayerInfoProxy"
function PlayerInfoProxy.prototype.____constructor(self)
end
function PlayerInfoProxy.Register(self)
    ApiClient:RegisterProxyHandler(PLAYER_INFO_PATTERN, ____exports.PlayerInfoProxy.Handle)
end
function PlayerInfoProxy.Handle(self, target, apiParameter, pathParams, callbackFunc)
    local steamId = pathParams.steamId
    local querys = {steamId = steamId}
    local ____opt_0 = apiParameter.querys
    local include = ____opt_0 and ____opt_0.include
    if include then
        querys.include = include
    end
    ApiHtmlProxy:Send(
        target,
        PROXY_PLAYER_INFO_PATH,
        querys,
        function(____, data)
            callbackFunc(nil, {StatusCode = 200, Body = data})
        end,
        function(____, reason)
            print((("[PlayerInfoProxy] steamId=" .. steamId) .. " proxy failed: ") .. reason)
            callbackFunc(nil, {StatusCode = 0, Body = ""})
        end
    )
end
return ____exports
