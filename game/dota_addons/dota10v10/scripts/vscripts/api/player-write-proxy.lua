local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local ____api_2Dhtml_2Dproxy = require("api.api-html-proxy")
local ApiHtmlProxy = ____api_2Dhtml_2Dproxy.ApiHtmlProxy
local ____base64url = require("utils.base64url")
local base64UrlEncode = ____base64url.base64UrlEncode
local PLAYER_WRITE_ROUTES = {{pattern = "/player/:steamId/setting", proxyPath = "/proxy/player-setting-put"}, {pattern = "/player/:steamId/game-preset", proxyPath = "/proxy/player-game-preset-put"}, {pattern = "/player/member-points/use", proxyPath = "/proxy/player-member-points-use-post"}, {pattern = "/player/conduct", proxyPath = "/proxy/player-conduct-post"}}
--- 把游戏内的玩家小写入（快捷键设置、游戏预设、会员积分、行为分）转成对应的代发路由
____exports.PlayerWriteProxy = __TS__Class()
local PlayerWriteProxy = ____exports.PlayerWriteProxy
PlayerWriteProxy.name = "PlayerWriteProxy"
function PlayerWriteProxy.prototype.____constructor(self)
end
function PlayerWriteProxy.Register(self)
    for ____, route in ipairs(PLAYER_WRITE_ROUTES) do
        ApiClient:RegisterProxyHandler(
            route.pattern,
            function(____, target, apiParameter, pathParams, callback) return ____exports.PlayerWriteProxy:Handle(
                route.proxyPath,
                target,
                apiParameter,
                pathParams,
                callback
            ) end
        )
    end
end
function PlayerWriteProxy.Handle(self, proxyPath, target, apiParameter, pathParams, callbackFunc)
    local querys = {body = base64UrlEncode(
        nil,
        json.encode(apiParameter.body or ({}))
    )}
    if pathParams.steamId ~= nil then
        querys.steamId = pathParams.steamId
    end
    ApiHtmlProxy:Send(
        target,
        proxyPath,
        querys,
        function(____, data)
            callbackFunc(nil, {StatusCode = 200, Body = data})
        end,
        function(____, reason)
            print((("[PlayerWriteProxy] " .. proxyPath) .. " failed: ") .. reason)
            callbackFunc(nil, {StatusCode = 0, Body = ""})
        end
    )
end
return ____exports
