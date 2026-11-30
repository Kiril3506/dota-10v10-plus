local ____lualib = require("lualib_bundle")
local __TS__StringSlice = ____lualib.__TS__StringSlice
local __TS__Class = ____lualib.__TS__Class
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local Set = ____lualib.Set
local __TS__New = ____lualib.__TS__New
local Map = ____lualib.Map
local ____exports = {}
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local ____api_2Dclient_2Elocal = require("api.api-client.local")
local GetLocalHostAPIKEY = ____api_2Dclient_2Elocal.GetLocalHostAPIKEY
local ____api_2Droute = require("api.api-route")
local ApiRoute = ____api_2Droute.ApiRoute
local ERROR_PREFIX = "ERR:"
local TIMEOUT_SECONDS = 10
--- 从代理响应体中取出 ERR:<code> 错误码；非 ERR 前缀视为成功数据。
-- API 恒返回 200，成败全靠 title 里这个前缀区分。
function ____exports.parseProxyError(self, data)
    if (string.find(data, ERROR_PREFIX, nil, true) or 0) - 1 ~= 0 then
        return nil
    end
    return __TS__StringSlice(data, #ERROR_PREFIX)
end
--- 通用客户端代发 HTTP 传输层：游廊对局里服务端拿不到 CreateHTTPRequestScriptVM
-- 请求对象时，选一名已连接的真人玩家，用其客户端的 DOTAHTMLPanel 代发 GET 请求，
-- 响应经由 title 带回。不认识任何业务路径，拆分/合并由各业务调用方自行实现。
____exports.ApiProxy = __TS__Class()
local ApiProxy = ____exports.ApiProxy
ApiProxy.name = "ApiProxy"
function ApiProxy.prototype.____constructor(self)
end
function ApiProxy.Initialize(self)
    CustomGameEventManager:RegisterListener(
        "api_proxy_ready",
        function(_, event) return ____exports.ApiProxy:onClientReady(event.PlayerID) end
    )
    CustomGameEventManager:RegisterListener(
        "api_proxy_response",
        function(_, event) return ____exports.ApiProxy:onResponse(event.PlayerID, event) end
    )
    CustomGameEventManager:RegisterListener(
        "api_proxy_failure",
        function(_, event) return ____exports.ApiProxy:onFailure(event.PlayerID, event) end
    )
end
function ApiProxy.Send(self, path, querys, onSuccess, onFailure)
    local requestId = ____exports.ApiProxy:nextRequestId()
    local url = ____exports.ApiProxy:buildUrl(path, querys, requestId)
    local request = {
        requestId = requestId,
        path = path,
        url = url,
        onSuccess = onSuccess,
        onFailure = onFailure,
        timerName = "",
        relayPlayerId = nil
    }
    request.timerName = Timers:CreateTimer(
        TIMEOUT_SECONDS,
        function()
            ____exports.ApiProxy:finish(requestId, nil, "timeout")
        end
    )
    ____exports.ApiProxy.pending:set(requestId, request)
    local relayPlayerId = ____exports.ApiProxy:selectRelayPlayer()
    if relayPlayerId == nil then
        print((("[ApiProxy] no relay player ready, queueing " .. requestId) .. " path=") .. path)
        local ____exports_ApiProxy_queue_0 = ____exports.ApiProxy.queue
        ____exports_ApiProxy_queue_0[#____exports_ApiProxy_queue_0 + 1] = request
        return
    end
    ____exports.ApiProxy:dispatch(request, relayPlayerId)
end
function ApiProxy.onClientReady(self, playerId)
    if ____exports.ApiProxy.readyPlayerIds:has(playerId) then
        return
    end
    ____exports.ApiProxy.readyPlayerIds:add(playerId)
    print(("[ApiProxy] player " .. tostring(playerId)) .. " ready")
    if #____exports.ApiProxy.queue == 0 then
        return
    end
    local relayPlayerId = ____exports.ApiProxy:selectRelayPlayer()
    if relayPlayerId == nil then
        return
    end
    local queued = ____exports.ApiProxy.queue
    ____exports.ApiProxy.queue = {}
    for ____, request in ipairs(queued) do
        if ____exports.ApiProxy.pending:has(request.requestId) then
            ____exports.ApiProxy:dispatch(request, relayPlayerId)
        end
    end
end
function ApiProxy.dispatch(self, request, relayPlayerId)
    local player = PlayerResource:GetPlayer(relayPlayerId)
    if not player then
        local ____exports_ApiProxy_queue_1 = ____exports.ApiProxy.queue
        ____exports_ApiProxy_queue_1[#____exports_ApiProxy_queue_1 + 1] = request
        return
    end
    request.relayPlayerId = relayPlayerId
    print((((("[ApiProxy] dispatch " .. request.requestId) .. " player=") .. tostring(relayPlayerId)) .. " url=") .. request.url)
    CustomGameEventManager:Send_ServerToPlayer(player, "api_proxy_request", {requestId = request.requestId, url = request.url})
end
function ApiProxy.onResponse(self, playerId, event)
    local titleLength = #event.requestId + 1 + #event.data
    print((((("[ApiProxy] response " .. event.requestId) .. " titleLength(approx)=") .. tostring(titleLength)) .. " dataLength=") .. tostring(#event.data))
    if not ____exports.ApiProxy:isFromRelayPlayer(playerId, event.requestId) then
        return
    end
    local errorCode = ____exports.parseProxyError(nil, event.data)
    if errorCode then
        ____exports.ApiProxy:finish(event.requestId, nil, errorCode)
        return
    end
    ____exports.ApiProxy:finish(event.requestId, event.data, nil)
end
function ApiProxy.onFailure(self, playerId, event)
    if not ____exports.ApiProxy:isFromRelayPlayer(playerId, event.requestId) then
        return
    end
    print((("[ApiProxy] client failure " .. event.requestId) .. " reason=") .. event.reason)
    ____exports.ApiProxy:finish(event.requestId, nil, event.reason)
end
function ApiProxy.isFromRelayPlayer(self, playerId, requestId)
    local request = ____exports.ApiProxy.pending:get(requestId)
    if not request then
        return false
    end
    if request.relayPlayerId ~= playerId then
        print((((("[ApiProxy] ignore " .. requestId) .. " from player ") .. tostring(playerId)) .. ", relay is ") .. tostring(request.relayPlayerId))
        return false
    end
    return true
end
function ApiProxy.finish(self, requestId, data, reason)
    local request = ____exports.ApiProxy.pending:get(requestId)
    if not request then
        return
    end
    ____exports.ApiProxy.pending:delete(requestId)
    ____exports.ApiProxy.queue = __TS__ArrayFilter(
        ____exports.ApiProxy.queue,
        function(____, r) return r.requestId ~= requestId end
    )
    Timers:RemoveTimer(request.timerName)
    if data ~= nil then
        request:onSuccess(data)
    else
        print((((("[ApiProxy] request " .. requestId) .. " path=") .. request.path) .. " failed: ") .. tostring(reason))
        request:onFailure(reason or "unknown")
    end
end
function ApiProxy.selectRelayPlayer(self)
    do
        local playerId = 0
        while playerId < DOTA_MAX_TEAM_PLAYERS do
            if PlayerResource:IsValidPlayer(playerId) and ____exports.ApiProxy.readyPlayerIds:has(playerId) and PlayerHelper:IsHumanPlayerByPlayerId(playerId) and PlayerResource:GetConnectionState(playerId) == DOTA_CONNECTION_STATE_CONNECTED then
                return playerId
            end
            playerId = playerId + 1
        end
    end
    return nil
end
function ApiProxy.nextRequestId(self)
    local ____exports_ApiProxy_2, ____seq_3 = ____exports.ApiProxy, "seq"
    ____exports_ApiProxy_2[____seq_3] = ____exports_ApiProxy_2[____seq_3] + 1
    local random = math.floor(math.random() * 1000000000)
    return (("p_" .. tostring(____exports.ApiProxy.seq)) .. "_") .. tostring(random)
end
function ApiProxy.buildUrl(self, path, querys, requestId)
    local apiKey = GetLocalHostAPIKEY(nil) or ApiClient:GetServerAuthKey()
    local parts = {"requestId=" .. requestId}
    for key in pairs(querys) do
        parts[#parts + 1] = (key .. "=") .. querys[key]
    end
    parts[#parts + 1] = "apiKey=" .. apiKey
    parts[#parts + 1] = "_=" .. tostring(math.floor(math.random() * 1000000000))
    return ((ApiRoute:GetBaseUrl() .. path) .. "?") .. table.concat(parts, "&")
end
ApiProxy.seq = 0
ApiProxy.readyPlayerIds = __TS__New(Set)
ApiProxy.pending = __TS__New(Map)
ApiProxy.queue = {}
return ____exports
