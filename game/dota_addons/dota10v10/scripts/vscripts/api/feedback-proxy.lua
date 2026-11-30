local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local ____api_2Dhtml_2Dproxy = require("api.api-html-proxy")
local ApiHtmlProxy = ____api_2Dhtml_2Dproxy.ApiHtmlProxy
local ____feedback = require("api.feedback")
local FEEDBACK_PATH = ____feedback.FEEDBACK_PATH
local ____base64url = require("utils.base64url")
local base64UrlEncode = ____base64url.base64UrlEncode
local PROXY_FEEDBACK_PATH = "/proxy/feedback-post"
local RATE_LIMIT_CODES = {"too_many_reports", "daily_limit_reached"}
--- 把游戏内反馈转成代发路由，限频错误码原样带回，让玩家看到与直连相同的提示
____exports.FeedbackProxy = __TS__Class()
local FeedbackProxy = ____exports.FeedbackProxy
FeedbackProxy.name = "FeedbackProxy"
function FeedbackProxy.prototype.____constructor(self)
end
function FeedbackProxy.Register(self)
    ApiClient:RegisterProxyHandler(
        FEEDBACK_PATH,
        function(____, target, apiParameter, _, callback) return ApiHtmlProxy:Send(
            target,
            PROXY_FEEDBACK_PATH,
            {body = base64UrlEncode(
                nil,
                json.encode(apiParameter.body or ({}))
            )},
            function(____, data)
                callback(nil, {StatusCode = 200, Body = data})
            end,
            function(____, reason)
                print("[FeedbackProxy] failed: " .. reason)
                local statusCode = __TS__ArrayIncludes(RATE_LIMIT_CODES, reason) and 429 or 0
                callback(nil, {StatusCode = statusCode, Body = reason})
            end
        ) end
    )
end
return ____exports
