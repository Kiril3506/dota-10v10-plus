local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local ____api_2Dhtml_2Dproxy = require("api.api-html-proxy")
local ApiHtmlProxy = ____api_2Dhtml_2Dproxy.ApiHtmlProxy
local ____base64url = require("utils.base64url")
local base64UrlEncode = ____base64url.base64UrlEncode
local DAILY_TASK_PATTERN = "/daily-task/:steamId"
local DAILY_TASK_REFRESH_PATH = "/daily-task/refresh"
local PROXY_DAILY_TASK_PATH = "/proxy/daily-task"
local PROXY_DAILY_TASK_REFRESH_PATH = "/proxy/daily-task-refresh-post"
--- 把每日任务的读取与刷新转成 /proxy/daily-task 与 /proxy/daily-task-refresh-post
____exports.DailyTaskProxy = __TS__Class()
local DailyTaskProxy = ____exports.DailyTaskProxy
DailyTaskProxy.name = "DailyTaskProxy"
function DailyTaskProxy.prototype.____constructor(self)
end
function DailyTaskProxy.Register(self)
    ApiClient:RegisterProxyHandler(DAILY_TASK_PATTERN, ____exports.DailyTaskProxy.HandleGet)
    ApiClient:RegisterProxyHandler(DAILY_TASK_REFRESH_PATH, ____exports.DailyTaskProxy.HandleRefresh)
end
function DailyTaskProxy.HandleGet(self, target, _apiParameter, pathParams, callbackFunc)
    ____exports.DailyTaskProxy:Send(
        target,
        PROXY_DAILY_TASK_PATH,
        {steamId = pathParams.steamId},
        pathParams.steamId,
        callbackFunc
    )
end
function DailyTaskProxy.HandleRefresh(self, target, apiParameter, _pathParams, callbackFunc)
    local body = apiParameter.body
    ____exports.DailyTaskProxy:Send(
        target,
        PROXY_DAILY_TASK_REFRESH_PATH,
        {body = base64UrlEncode(
            nil,
            json.encode(body)
        )},
        tostring(body.steamId),
        callbackFunc
    )
end
function DailyTaskProxy.Send(self, target, proxyPath, querys, steamId, callbackFunc)
    ApiHtmlProxy:Send(
        target,
        proxyPath,
        querys,
        function(____, data)
            callbackFunc(nil, {StatusCode = 200, Body = data})
        end,
        function(____, reason)
            print((((("[DailyTaskProxy] steamId=" .. steamId) .. " ") .. proxyPath) .. " failed: ") .. reason)
            callbackFunc(nil, {StatusCode = 0, Body = ""})
        end
    )
end
return ____exports
