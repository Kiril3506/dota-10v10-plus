--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____api_2Dproxy = require("api.api-proxy")
local parseProxyError = ____api_2Dproxy.parseProxyError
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
return ____exports
