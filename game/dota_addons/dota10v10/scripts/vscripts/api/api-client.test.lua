--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local HttpMethod = ____api_2Dclient.HttpMethod
local matchProxyPath = ____api_2Dclient.matchProxyPath
describe(
    nil,
    "matchProxyPath",
    function()
        it(
            nil,
            "matches a literal pattern without path params",
            function()
                expect(
                    nil,
                    matchProxyPath(nil, "/game/start", "/game/start")
                ):toEqual({})
            end
        )
        it(
            nil,
            "takes the value of a `:` segment",
            function()
                expect(
                    nil,
                    matchProxyPath(nil, "/player/:steamId/info", "/player/123/info")
                ):toEqual({steamId = "123"})
            end
        )
        it(
            nil,
            "does not match when a literal segment differs",
            function()
                expect(
                    nil,
                    matchProxyPath(nil, "/player/:steamId/info", "/player/123/setting")
                ):toBeUndefined()
            end
        )
        it(
            nil,
            "does not match when the segment count differs",
            function()
                expect(
                    nil,
                    matchProxyPath(nil, "/player/:steamId/info", "/player/123")
                ):toBeUndefined()
                expect(
                    nil,
                    matchProxyPath(nil, "/player/:steamId/info", "/player/123/info/extra")
                ):toBeUndefined()
            end
        )
    end
)
describe(
    nil,
    "ApiClient.sendWithRetry",
    function()
        local callbackCallCount = 0
        beforeEach(
            nil,
            function()
                _G.print = jest:fn()
                callbackCallCount = 0
            end
        )
        afterEach(
            nil,
            function()
                jest:restoreAllMocks()
            end
        )
        local function mockSendWithBodies(____, ...)
            local bodies = {...}
            return jest:spyOn(ApiClient, "send"):mockImplementation(function(____, _apiParameter, callbackFunc)
                local ____bodies_1 = bodies
                local ____callbackCallCount_0 = callbackCallCount
                callbackCallCount = ____callbackCallCount_0 + 1
                local body = ____bodies_1[math.min(____callbackCallCount_0, #bodies - 1) + 1]
                callbackFunc(nil, {StatusCode = 200, Body = body})
            end)
        end
        it(
            nil,
            "retries an empty 200 body and calls failureFunc after the default three attempts",
            function()
                local sendSpy = mockSendWithBodies(nil, "")
                local successFunc = jest:fn()
                local failureFunc = jest:fn()
                ApiClient:sendWithRetry({
                    method = HttpMethod.POST,
                    path = "/game/end",
                    successFunc = successFunc,
                    failureFunc = failureFunc,
                    validateResponse = function(____, body) return body == "OK" end
                })
                expect(nil, sendSpy):toHaveBeenCalledTimes(3)
                expect(nil, successFunc)["not"]:toHaveBeenCalled()
                expect(nil, failureFunc):toHaveBeenCalledTimes(1)
                expect(nil, failureFunc):toHaveBeenCalledWith("")
            end
        )
        it(
            nil,
            "succeeds when a later attempt returns OK",
            function()
                local sendSpy = mockSendWithBodies(nil, "", "OK")
                local successFunc = jest:fn()
                local failureFunc = jest:fn()
                ApiClient:sendWithRetry({
                    method = HttpMethod.POST,
                    path = "/game/end",
                    successFunc = successFunc,
                    failureFunc = failureFunc,
                    validateResponse = function(____, body) return body == "OK" end
                })
                expect(nil, sendSpy):toHaveBeenCalledTimes(2)
                expect(nil, successFunc):toHaveBeenCalledTimes(1)
                expect(nil, successFunc):toHaveBeenCalledWith("OK")
                expect(nil, failureFunc)["not"]:toHaveBeenCalled()
            end
        )
        it(
            nil,
            "accepts an empty 200 body when validateResponse is not provided",
            function()
                local sendSpy = mockSendWithBodies(nil, "")
                local successFunc = jest:fn()
                ApiClient:sendWithRetry({method = HttpMethod.POST, path = "/player/setting", successFunc = successFunc})
                expect(nil, sendSpy):toHaveBeenCalledTimes(1)
                expect(nil, successFunc):toHaveBeenCalledTimes(1)
                expect(nil, successFunc):toHaveBeenCalledWith("")
            end
        )
    end
)
return ____exports
