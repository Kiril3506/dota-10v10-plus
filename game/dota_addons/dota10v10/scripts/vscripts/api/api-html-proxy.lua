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
local API_KEY_PARAM = "apiKey="
local TIMEOUT_SECONDS = 10
local QUEUE_TIMEOUT_SECONDS = 60
--- 遮掉网址里的 apiKey 再输出。日志会随 console.log 落盘，玩家拿得到。
-- 手写切片而非正则：TSTL 不支持 JS 正则。
function ____exports.maskApiKey(self, url)
    local keyStart = (string.find(url, API_KEY_PARAM, nil, true) or 0) - 1
    if keyStart < 0 then
        return url
    end
    local valueStart = keyStart + #API_KEY_PARAM
    local valueEnd = (string.find(
        url,
        "&",
        math.max(valueStart + 1, 1),
        true
    ) or 0) - 1
    local masked = __TS__StringSlice(url, 0, valueStart) .. "***"
    return valueEnd < 0 and masked or masked .. __TS__StringSlice(url, valueEnd)
end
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
____exports.ApiHtmlProxy = __TS__Class()
local ApiHtmlProxy = ____exports.ApiHtmlProxy
ApiHtmlProxy.name = "ApiHtmlProxy"
function ApiHtmlProxy.prototype.____constructor(self)
end
function ApiHtmlProxy.GetBodyBudget(self, target, path)
    local url = ____exports.ApiHtmlProxy:buildUrl(target, path, {body = ""}, "p_9999999999_999999999")
    return math.max(0, 7000 - #url - 32)
end
function ApiHtmlProxy.Initialize(self)
    CustomGameEventManager:RegisterListener(
        "api_html_proxy_ready",
        function(_, event) return ____exports.ApiHtmlProxy:onClientReady(event.PlayerID) end
    )
    CustomGameEventManager:RegisterListener(
        "api_html_proxy_response",
        function(_, event) return ____exports.ApiHtmlProxy:onResponse(event.PlayerID, event) end
    )
    CustomGameEventManager:RegisterListener(
        "api_html_proxy_failure",
        function(_, event) return ____exports.ApiHtmlProxy:onFailure(event.PlayerID, event) end
    )
end
function ApiHtmlProxy.Send(self, target, path, querys, onSuccess, onFailure, timeoutSeconds)
    if timeoutSeconds == nil then
        timeoutSeconds = TIMEOUT_SECONDS
    end
    local requestId = ____exports.ApiHtmlProxy:nextRequestId()
    local url = ____exports.ApiHtmlProxy:buildUrl(target, path, querys, requestId)
    local request = {
        requestId = requestId,
        path = path,
        url = url,
        onSuccess = onSuccess,
        onFailure = onFailure,
        timerName = "",
        relayPlayerId = nil,
        timeoutSeconds = timeoutSeconds
    }
    ____exports.ApiHtmlProxy:startTimeout(request, QUEUE_TIMEOUT_SECONDS)
    ____exports.ApiHtmlProxy.pending:set(requestId, request)
    local relayPlayerId = ____exports.ApiHtmlProxy:selectRelayPlayer()
    if relayPlayerId == nil then
        print((("[ApiHtmlProxy] no relay player ready, queueing " .. requestId) .. " path=") .. path)
        local ____exports_ApiHtmlProxy_queue_0 = ____exports.ApiHtmlProxy.queue
        ____exports_ApiHtmlProxy_queue_0[#____exports_ApiHtmlProxy_queue_0 + 1] = request
        return
    end
    ____exports.ApiHtmlProxy:dispatch(request, relayPlayerId)
end
function ApiHtmlProxy.onClientReady(self, playerId)
    if playerId < 0 then
        return
    end
    local player = PlayerResource:GetPlayer(playerId)
    if player then
        CustomGameEventManager:Send_ServerToPlayer(player, "api_html_proxy_ack", {})
    end
    if ____exports.ApiHtmlProxy.readyPlayerIds:has(playerId) then
        return
    end
    ____exports.ApiHtmlProxy.readyPlayerIds:add(playerId)
    print(("[ApiHtmlProxy] player " .. tostring(playerId)) .. " ready")
    if #____exports.ApiHtmlProxy.queue == 0 then
        return
    end
    local relayPlayerId = ____exports.ApiHtmlProxy:selectRelayPlayer()
    if relayPlayerId == nil then
        return
    end
    local queued = ____exports.ApiHtmlProxy.queue
    ____exports.ApiHtmlProxy.queue = {}
    for ____, request in ipairs(queued) do
        if ____exports.ApiHtmlProxy.pending:has(request.requestId) then
            ____exports.ApiHtmlProxy:dispatch(request, relayPlayerId)
        end
    end
end
function ApiHtmlProxy.dispatch(self, request, relayPlayerId)
    local player = PlayerResource:GetPlayer(relayPlayerId)
    if not player then
        local ____exports_ApiHtmlProxy_queue_1 = ____exports.ApiHtmlProxy.queue
        ____exports_ApiHtmlProxy_queue_1[#____exports_ApiHtmlProxy_queue_1 + 1] = request
        return
    end
    request.relayPlayerId = relayPlayerId
    ____exports.ApiHtmlProxy:startTimeout(request, request.timeoutSeconds)
    print((((("[ApiHtmlProxy] dispatch " .. request.requestId) .. " player=") .. tostring(relayPlayerId)) .. " url=") .. ____exports.maskApiKey(nil, request.url))
    CustomGameEventManager:Send_ServerToPlayer(player, "api_html_proxy_request", {requestId = request.requestId, url = request.url})
end
function ApiHtmlProxy.startTimeout(self, request, seconds)
    if request.timerName ~= "" then
        Timers:RemoveTimer(request.timerName)
    end
    request.timerName = Timers:CreateTimer(
        seconds,
        function()
            ____exports.ApiHtmlProxy:cancelOnClient(request)
            ____exports.ApiHtmlProxy:markRelayFailed(request.relayPlayerId)
            ____exports.ApiHtmlProxy:finish(request.requestId, nil, "timeout")
        end
    )
end
function ApiHtmlProxy.cancelOnClient(self, request)
    if request.relayPlayerId == nil then
        return
    end
    local player = PlayerResource:GetPlayer(request.relayPlayerId)
    if not player then
        return
    end
    CustomGameEventManager:Send_ServerToPlayer(player, "api_html_proxy_cancel", {requestId = request.requestId})
end
function ApiHtmlProxy.onResponse(self, playerId, event)
    if not ____exports.ApiHtmlProxy:isFromRelayPlayer(playerId, event.requestId) then
        return
    end
    local errorCode = ____exports.parseProxyError(nil, event.data)
    if errorCode then
        ____exports.ApiHtmlProxy:finish(event.requestId, nil, errorCode)
        return
    end
    ____exports.ApiHtmlProxy:finish(event.requestId, event.data, nil)
end
function ApiHtmlProxy.onFailure(self, playerId, event)
    if not ____exports.ApiHtmlProxy:isFromRelayPlayer(playerId, event.requestId) then
        return
    end
    print((("[ApiHtmlProxy] client failure " .. event.requestId) .. " reason=") .. event.reason)
    ____exports.ApiHtmlProxy:markRelayFailed(playerId)
    ____exports.ApiHtmlProxy:finish(event.requestId, nil, event.reason)
end
function ApiHtmlProxy.isFromRelayPlayer(self, playerId, requestId)
    local request = ____exports.ApiHtmlProxy.pending:get(requestId)
    if not request then
        return false
    end
    if request.relayPlayerId ~= playerId then
        print((((("[ApiHtmlProxy] ignore " .. requestId) .. " from player ") .. tostring(playerId)) .. ", relay is ") .. tostring(request.relayPlayerId))
        return false
    end
    return true
end
function ApiHtmlProxy.finish(self, requestId, data, reason)
    local request = ____exports.ApiHtmlProxy.pending:get(requestId)
    if not request then
        return
    end
    ____exports.ApiHtmlProxy.pending:delete(requestId)
    ____exports.ApiHtmlProxy.queue = __TS__ArrayFilter(
        ____exports.ApiHtmlProxy.queue,
        function(____, r) return r.requestId ~= requestId end
    )
    Timers:RemoveTimer(request.timerName)
    if data ~= nil then
        request:onSuccess(data)
    else
        print((((("[ApiHtmlProxy] request " .. requestId) .. " path=") .. request.path) .. " failed: ") .. tostring(reason))
        request:onFailure(reason or "unknown")
    end
end
function ApiHtmlProxy.markRelayFailed(self, relayPlayerId)
    if relayPlayerId == nil then
        return
    end
    if ____exports.ApiHtmlProxy.failedPlayerIds:has(relayPlayerId) then
        return
    end
    ____exports.ApiHtmlProxy.failedPlayerIds:add(relayPlayerId)
    print(("[ApiHtmlProxy] player " .. tostring(relayPlayerId)) .. " failed to relay")
end
function ApiHtmlProxy.selectRelayPlayer(self)
    local relayPlayerId = ____exports.ApiHtmlProxy:findRelayPlayer()
    if relayPlayerId ~= nil then
        return relayPlayerId
    end
    ____exports.ApiHtmlProxy.failedPlayerIds:clear()
    return ____exports.ApiHtmlProxy:findRelayPlayer()
end
function ApiHtmlProxy.findRelayPlayer(self)
    do
        local playerId = 0
        while playerId < DOTA_MAX_TEAM_PLAYERS do
            if PlayerResource:IsValidPlayer(playerId) and not ____exports.ApiHtmlProxy.failedPlayerIds:has(playerId) and ____exports.ApiHtmlProxy.readyPlayerIds:has(playerId) and PlayerHelper:IsHumanPlayerByPlayerId(playerId) and ____exports.ApiHtmlProxy:isOnline(playerId) then
                return playerId
            end
            playerId = playerId + 1
        end
    end
    return nil
end
function ApiHtmlProxy.isOnline(self, playerId)
    local state = PlayerResource:GetConnectionState(playerId)
    return state == DOTA_CONNECTION_STATE_CONNECTED or state == DOTA_CONNECTION_STATE_LOADING
end
function ApiHtmlProxy.nextRequestId(self)
    local ____exports_ApiHtmlProxy_2, ____seq_3 = ____exports.ApiHtmlProxy, "seq"
    ____exports_ApiHtmlProxy_2[____seq_3] = ____exports_ApiHtmlProxy_2[____seq_3] + 1
    local random = math.floor(math.random() * 1000000000)
    return (("p_" .. tostring(____exports.ApiHtmlProxy.seq)) .. "_") .. tostring(random)
end
function ApiHtmlProxy.buildUrl(self, target, path, querys, requestId)
    local apiKey = GetLocalHostAPIKEY(nil) or ApiClient:GetServerAuthKey()
    local parts = {"requestId=" .. requestId}
    for key in pairs(querys) do
        parts[#parts + 1] = (key .. "=") .. querys[key]
    end
    parts[#parts + 1] = "apiKey=" .. apiKey
    parts[#parts + 1] = "_=" .. tostring(math.floor(math.random() * 1000000000))
    return ((ApiRoute:GetBaseUrl(target) .. path) .. "?") .. table.concat(parts, "&")
end
ApiHtmlProxy.seq = 0
ApiHtmlProxy.readyPlayerIds = __TS__New(Set)
ApiHtmlProxy.failedPlayerIds = __TS__New(Set)
ApiHtmlProxy.pending = __TS__New(Map)
ApiHtmlProxy.queue = {}
return ____exports
