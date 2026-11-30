--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____api_2Droute = require("api.api-route")
local ApiRoute = ____api_2Droute.ApiRoute
describe(
    nil,
    "ApiRoute",
    function()
        it:each({{true, "US", true, "direct"}, {true, "US", false, "direct"}, {true, "CN", true, "cn-proxy"}, {true, "CN", false, "direct"}})(
            nil,
            "selects direct probe available=%s country=%s proxy available=%s as %s",
            function(____, directProbeAvailable, country, proxyAvailable, expected)
                expect(
                    nil,
                    ApiRoute:ChooseTarget(directProbeAvailable, country, proxyAvailable)
                ):toBe(expected)
            end
        )
        it(
            nil,
            "uses direct when a successful direct probe has no country",
            function()
                local country
                expect(
                    nil,
                    ApiRoute:ChooseTarget(true, country, true)
                ):toBe("direct")
            end
        )
        it(
            nil,
            "uses the proxy only when the direct probe fails",
            function()
                local country
                expect(
                    nil,
                    ApiRoute:ChooseTarget(false, country, true)
                ):toBe("cn-proxy")
            end
        )
        it(
            nil,
            "uses direct when neither probe succeeds",
            function()
                local country
                expect(
                    nil,
                    ApiRoute:ChooseTarget(false, country, false)
                ):toBe("direct")
            end
        )
        it(
            nil,
            "uses the selected target base URL",
            function()
                ApiRoute:SetTarget("cn-proxy")
                expect(
                    nil,
                    ApiRoute:GetBaseUrl()
                ):toBe("https://1491237865-7au6o0ylxt.ap-guangzhou.tencentscf.com/api")
            end
        )
    end
)
return ____exports
