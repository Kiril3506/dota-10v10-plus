local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread
local Error = ____lualib.Error
local RangeError = ____lualib.RangeError
local ReferenceError = ____lualib.ReferenceError
local SyntaxError = ____lualib.SyntaxError
local TypeError = ____lualib.TypeError
local URIError = ____lualib.URIError
local __TS__New = ____lualib.__TS__New
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local HttpMethod = ____api_2Dclient.HttpMethod
local ____api_2Dhtml_2Dproxy = require("api.api-html-proxy")
local ApiHtmlProxy = ____api_2Dhtml_2Dproxy.ApiHtmlProxy
local ____api_2Droute = require("api.api-route")
local ApiRoute = ____api_2Droute.ApiRoute
local ____base64url = require("utils.base64url")
local base64UrlEncode = ____base64url.base64UrlEncode
____exports.HERO_ITEM_USAGE_PATH = "/game/hero-item-usage"
____exports.PROXY_HERO_ITEM_USAGE_PATH = "/proxy/game-hero-item-usage-post"
--- Splits item history into independent requests that fit the relay budget.
function ____exports.splitHeroItemUsage(self, usage, maxBodyLength)
    local requests = {}
    local request = __TS__ObjectAssign({}, usage, {items = {}})
    for ____, item in ipairs(usage.items) do
        do
            local ____request_1 = request
            local ____array_0 = __TS__SparseArrayNew(unpack(request.items))
            __TS__SparseArrayPush(____array_0, item)
            local candidate = __TS__ObjectAssign(
                {},
                ____request_1,
                {items = {__TS__SparseArraySpread(____array_0)}}
            )
            if #base64UrlEncode(
                nil,
                json.encode(candidate)
            ) <= maxBodyLength then
                request = candidate
                goto __continue3
            end
            if #request.items == 0 then
                error(
                    __TS__New(Error, "Item usage exceeds relay budget"),
                    0
                )
            end
            requests[#requests + 1] = request
            request = __TS__ObjectAssign({}, usage, {items = {item}})
            if #base64UrlEncode(
                nil,
                json.encode(request)
            ) > maxBodyLength then
                error(
                    __TS__New(Error, "Item usage exceeds relay budget"),
                    0
                )
            end
        end
        ::__continue3::
    end
    if #base64UrlEncode(
        nil,
        json.encode(request)
    ) > maxBodyLength then
        error(
            __TS__New(Error, "Item usage exceeds relay budget"),
            0
        )
    end
    requests[#requests + 1] = request
    return requests
end
____exports.HeroItemUsageApi = __TS__Class()
local HeroItemUsageApi = ____exports.HeroItemUsageApi
HeroItemUsageApi.name = "HeroItemUsageApi"
function HeroItemUsageApi.prototype.____constructor(self)
end
function HeroItemUsageApi.Register(self)
    ApiClient:RegisterProxyHandler(
        ____exports.HERO_ITEM_USAGE_PATH,
        function(____, target, parameter, _, callback)
            ApiHtmlProxy:Send(
                target,
                ____exports.PROXY_HERO_ITEM_USAGE_PATH,
                {body = base64UrlEncode(
                    nil,
                    json.encode(parameter.body)
                )},
                function(____, data) return callback(nil, {StatusCode = 200, Body = data}) end,
                function(____, reason) return callback(nil, {StatusCode = 0, Body = reason}) end
            )
        end
    )
end
function HeroItemUsageApi.Send(self, usage)
    local budget = ApiHtmlProxy:GetBodyBudget(
        ApiRoute:GetTarget(),
        ____exports.PROXY_HERO_ITEM_USAGE_PATH
    )
    for ____, request in ipairs(____exports.splitHeroItemUsage(nil, usage, budget)) do
        ApiClient:sendWithRetry({
            method = HttpMethod.POST,
            path = ____exports.HERO_ITEM_USAGE_PATH,
            body = request,
            retryTimes = 1,
            successFunc = function() return nil end,
            failureFunc = function(____, data) return print("[HeroItemUsage] upload failed: " .. data) end
        })
    end
end
return ____exports
