local ____lualib = require("lualib_bundle")
local __TS__ObjectRest = ____lualib.__TS__ObjectRest
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local ____api_2Dhtml_2Dproxy = require("api.api-html-proxy")
local ApiHtmlProxy = ____api_2Dhtml_2Dproxy.ApiHtmlProxy
local ____base64url = require("utils.base64url")
local base64UrlEncode = ____base64url.base64UrlEncode
local GAME_END_LOCAL_PATH = "/game/end/local"
local PROXY_GAME_END_LOCAL_PATH = "/proxy/game-end-local-post"
local MAX_ATTEMPTS = 3
local NON_RETRYABLE_REASONS = {"bad_request", "unauthorized", "not_found", "too_long"}
local ALL_FAILED_STATUS = 408
--- 把整场结算按真人玩家拆成自包含请求，bot 行只在这里丢弃
function ____exports.splitGameEndByPlayer(self, gameEnd)
    local ____gameEnd_0 = gameEnd
    local perf = ____gameEnd_0.perf
    local shared = __TS__ObjectRest(____gameEnd_0, {perf = true})
    local requests = {}
    for ____, player in ipairs(gameEnd.players) do
        do
            if player.steamId <= 0 then
                goto __continue3
            end
            local _playerId = player.playerId
            local playerPayload = __TS__ObjectRest(player, {playerId = true})
            local request = __TS__ObjectAssign({}, shared, {players = {playerPayload}})
            if #requests == 0 and perf then
                request.perf = perf
            end
            requests[#requests + 1] = request
        end
        ::__continue3::
    end
    return requests
end
--- 把逐人代发的完成人数折成交给外层的结果：至少一人完成按后端成功的约定回 OK
function ____exports.buildSettledResponse(self, total, succeeded)
    if succeeded > 0 then
        return {StatusCode = 200, Body = "OK"}
    end
    return {StatusCode = ALL_FAILED_STATUS, Body = ""}
end
function ____exports.canRetryGameEnd(self, reason, attempt)
    return attempt < MAX_ATTEMPTS and __TS__ArrayIndexOf(NON_RETRYABLE_REASONS, reason) < 0
end
--- 把 /game/end/local 按玩家拆成多条 /proxy/game-end-local-post 并行请求，失败的玩家单独重试
____exports.GameEndProxy = __TS__Class()
local GameEndProxy = ____exports.GameEndProxy
GameEndProxy.name = "GameEndProxy"
function GameEndProxy.prototype.____constructor(self)
end
function GameEndProxy.Register(self)
    ApiClient:RegisterProxyHandler(GAME_END_LOCAL_PATH, ____exports.GameEndProxy.Handle)
end
function GameEndProxy.Handle(self, target, apiParameter, _pathParams, callbackFunc)
    local requests = ____exports.splitGameEndByPlayer(nil, apiParameter.body)
    if #requests == 0 then
        print("[GameEndProxy] no human players to settle")
        callbackFunc(nil, {StatusCode = 0, Body = ""})
        return
    end
    local pending = #requests
    local succeeded = 0
    local function onOneDone(____, ok)
        if ok then
            succeeded = succeeded + 1
        end
        pending = pending - 1
        if pending > 0 then
            return
        end
        print((("[GameEndProxy] settled total=" .. tostring(#requests)) .. " succeeded=") .. tostring(succeeded))
        callbackFunc(
            nil,
            ____exports.buildSettledResponse(nil, #requests, succeeded)
        )
    end
    for ____, request in ipairs(requests) do
        ____exports.GameEndProxy:sendOne(
            target,
            request,
            1,
            apiParameter.timeoutSeconds,
            onOneDone
        )
    end
end
function GameEndProxy.sendOne(self, target, request, attempt, timeoutSeconds, onDone)
    local steamId = request.players[1].steamId
    ApiHtmlProxy:Send(
        target,
        PROXY_GAME_END_LOCAL_PATH,
        {body = base64UrlEncode(
            nil,
            json.encode(request)
        )},
        function(____, data)
            if not ____exports.GameEndProxy:isRecorded(data) then
                print((("[GameEndProxy] steamId=" .. tostring(steamId)) .. " settlement not recorded: ") .. data)
            end
            onDone(nil, true)
        end,
        function(____, reason)
            print((((("[GameEndProxy] steamId=" .. tostring(steamId)) .. " attempt=") .. tostring(attempt)) .. " failed: ") .. reason)
            if not ____exports.canRetryGameEnd(nil, reason, attempt) then
                onDone(nil, false)
                return
            end
            ____exports.GameEndProxy:sendOne(
                target,
                request,
                attempt + 1,
                timeoutSeconds,
                onDone
            )
        end,
        timeoutSeconds
    )
end
function GameEndProxy.isRecorded(self, data)
    do
        local function ____catch()
            return true, false
        end
        local ____try, ____hasReturned, ____returnValue = pcall(function()
            return true, (json.decode(data)).recorded == true
        end)
        if not ____try then
            ____hasReturned, ____returnValue = ____catch()
        end
        if ____hasReturned then
            return ____returnValue
        end
    end
end
return ____exports
