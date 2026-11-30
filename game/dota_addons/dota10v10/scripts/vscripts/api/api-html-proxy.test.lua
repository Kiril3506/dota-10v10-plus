--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____api_2Dhtml_2Dproxy = require("api.api-html-proxy")
local maskApiKey = ____api_2Dhtml_2Dproxy.maskApiKey
local parseProxyError = ____api_2Dhtml_2Dproxy.parseProxyError
describe(
    nil,
    "parseProxyError",
    function()
        it(
            nil,
            "extracts the error code from an ERR: prefixed response",
            function()
                expect(
                    nil,
                    parseProxyError(nil, "ERR:not_found")
                ):toBe("not_found")
            end
        )
        it(
            nil,
            "returns undefined for a normal JSON response",
            function()
                expect(
                    nil,
                    parseProxyError(nil, "{\"id\":\"123\"}")
                ):toBeUndefined()
            end
        )
        it(
            nil,
            "returns undefined for an empty object response",
            function()
                expect(
                    nil,
                    parseProxyError(nil, "{}")
                ):toBeUndefined()
            end
        )
        it(
            nil,
            "does not match ERR: appearing outside the prefix position",
            function()
                expect(
                    nil,
                    parseProxyError(nil, "{\"message\":\"ERR:not_found\"}")
                ):toBeUndefined()
            end
        )
    end
)
describe(
    nil,
    "maskApiKey",
    function()
        it(
            nil,
            "遮住位于网址中间的 apiKey，保留其后的参数",
            function()
                expect(
                    nil,
                    maskApiKey(nil, "https://a.com/api/proxy/x?requestId=p_1&apiKey=deadbeef&_=42")
                ):toBe("https://a.com/api/proxy/x?requestId=p_1&apiKey=***&_=42")
            end
        )
        it(
            nil,
            "遮住位于末尾的 apiKey",
            function()
                expect(
                    nil,
                    maskApiKey(nil, "https://a.com/api/proxy/x?requestId=p_1&apiKey=deadbeef")
                ):toBe("https://a.com/api/proxy/x?requestId=p_1&apiKey=***")
            end
        )
        it(
            nil,
            "没有 apiKey 时原样返回",
            function()
                local url = "https://a.com/api/proxy/x?requestId=p_1&_=42"
                expect(
                    nil,
                    maskApiKey(nil, url)
                ):toBe(url)
            end
        )
        it(
            nil,
            "空值的 apiKey 也不会漏出后面的参数",
            function()
                expect(
                    nil,
                    maskApiKey(nil, "https://a.com/x?apiKey=&_=42")
                ):toBe("https://a.com/x?apiKey=***&_=42")
            end
        )
    end
)
return ____exports
