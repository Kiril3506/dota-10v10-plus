local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local ____api_2Dhtml_2Dproxy = require("api.api-html-proxy")
local ApiHtmlProxy = ____api_2Dhtml_2Dproxy.ApiHtmlProxy
local ____base64url = require("utils.base64url")
local base64UrlEncode = ____base64url.base64UrlEncode
local ORDER_CREATE_PATH = "/alipay/order/create"
local ORDER_QUERY_PATH = "/alipay/order/query"
local PROXY_ORDER_CREATE_PATH = "/proxy/alipay-order-create-post"
local PROXY_ORDER_QUERY_PATH = "/proxy/alipay-order-query"
--- 把支付宝下单与订单状态查询转成对应的代发路由
____exports.AlipayProxy = __TS__Class()
local AlipayProxy = ____exports.AlipayProxy
AlipayProxy.name = "AlipayProxy"
function AlipayProxy.prototype.____constructor(self)
end
function AlipayProxy.Register(self)
    ApiClient:RegisterProxyHandler(
        ORDER_CREATE_PATH,
        function(____, target, apiParameter, _, callback) return ____exports.AlipayProxy:Send(
            target,
            PROXY_ORDER_CREATE_PATH,
            {body = base64UrlEncode(
                nil,
                json.encode(apiParameter.body or ({}))
            )},
            callback
        ) end
    )
    ApiClient:RegisterProxyHandler(
        ORDER_QUERY_PATH,
        function(____, target, apiParameter, _, callback) return ____exports.AlipayProxy:Send(target, PROXY_ORDER_QUERY_PATH, apiParameter.querys or ({}), callback) end
    )
end
function AlipayProxy.Send(self, target, proxyPath, querys, callbackFunc)
    ApiHtmlProxy:Send(
        target,
        proxyPath,
        querys,
        function(____, data)
            callbackFunc(nil, {StatusCode = 200, Body = data})
        end,
        function(____, reason)
            print((("[AlipayProxy] " .. proxyPath) .. " failed: ") .. reason)
            callbackFunc(nil, {StatusCode = 0, Body = ""})
        end
    )
end
return ____exports
