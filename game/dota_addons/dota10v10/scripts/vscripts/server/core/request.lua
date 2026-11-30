local ____lualib = require("lualib_bundle")
local __TS__ArrayIsArray = ____lualib.__TS__ArrayIsArray
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local __TS__ObjectEntries = ____lualib.__TS__ObjectEntries
local __TS__StringReplace = ____lualib.__TS__StringReplace
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArrayReduce = ____lualib.__TS__ArrayReduce
local __TS__StringIncludes = ____lualib.__TS__StringIncludes
local __TS__Promise = ____lualib.__TS__Promise
local __TS__New = ____lualib.__TS__New
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter
local __TS__Await = ____lualib.__TS__Await
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local ____exports = {}
local ____OpenAPI = require("server.core.OpenAPI")
local NoSignatureURLs = ____OpenAPI.NoSignatureURLs
local function isDefined(____, value)
    return value ~= nil and value ~= nil
end
local function isString(____, value)
    return type(value) == "string"
end
local function getQueryString(____, params)
    local qs = {}
    local function append(____, key, value)
        qs[#qs + 1] = (encodeURIComponent(nil, key) .. "=") .. encodeURIComponent(
            nil,
            tostring(value)
        )
    end
    local process
    process = function(____, key, value)
        if isDefined(nil, value) then
            if __TS__ArrayIsArray(value) then
                __TS__ArrayForEach(
                    value,
                    function(____, v)
                        process(nil, key, v)
                    end
                )
            elseif type(value) == "table" then
                __TS__ArrayForEach(
                    __TS__ObjectEntries(value),
                    function(____, ____bindingPattern0)
                        local v
                        local k
                        k = ____bindingPattern0[1]
                        v = ____bindingPattern0[2]
                        process(
                            nil,
                            ((key .. "[") .. tostring(k)) .. "]",
                            v
                        )
                    end
                )
            else
                append(nil, key, value)
            end
        end
    end
    __TS__ArrayForEach(
        __TS__ObjectEntries(params),
        function(____, ____bindingPattern0)
            local value
            local key
            key = ____bindingPattern0[1]
            value = ____bindingPattern0[2]
            process(nil, key, value)
        end
    )
    if #qs > 0 then
        return "?" .. table.concat(qs, "&")
    end
    return ""
end
local function getUrl(____, config, options)
    local path = __TS__StringReplace(options.url, "{api-version}", config.VERSION)
    local url = config.BASE .. path
    if options.query then
        return url .. getQueryString(nil, options.query)
    end
    return url
end
local function getHeaders(____, config, options)
    local headers = __TS__ArrayReduce(
        __TS__ArrayFilter(
            __TS__ObjectEntries(__TS__ObjectAssign({Accept = "application/json"}, config.HEADERS, options.headers)),
            function(____, ____bindingPattern0)
                local value
                local _ = ____bindingPattern0[1]
                value = ____bindingPattern0[2]
                return isDefined(nil, value)
            end
        ),
        function(____, headers, ____bindingPattern0)
            local value
            local key
            key = ____bindingPattern0[1]
            value = ____bindingPattern0[2]
            return __TS__ObjectAssign(
                {},
                headers,
                {[key] = tostring(value)}
            )
        end,
        {}
    )
    if options.body then
        if options.mediaType then
            headers["Content-Type"] = options.mediaType
        elseif isString(nil, options.body) then
            headers["Content-Type"] = "text/plain"
        end
    end
    return headers
end
local function getRequestBody(____, options)
    if options.body then
        local ____opt_0 = options.mediaType
        if ____opt_0 and __TS__StringIncludes(options.mediaType, "/json") then
            return json.encode(options.body)
        elseif isString(nil, options.body) then
            return options.body
        else
            return json.encode(options.body)
        end
    end
    return nil
end
local function throwError(____, result)
    local errors = {
        [400] = "Bad Request",
        [401] = "Unauthorized",
        [403] = "Forbidden",
        [404] = "Not Found",
        [500] = "Internal Server Error",
        [502] = "Bad Gateway",
        [503] = "Service Unavailable"
    }
    local __error = errors[result.StatusCode]
    if __error ~= nil then
        error(__error)
    end
    if result.StatusCode ~= 200 then
    end
end
____exports.sendRequest = function(____, config, options, url, body, headers, sign, authKey)
    return __TS__AsyncAwaiter(function(____awaiter_resolve)
        local request = CreateHTTPRequestScriptVM(options.method, url)
        for ____, ____value in ipairs(__TS__ObjectEntries(headers)) do
            local k = ____value[1]
            local v = ____value[2]
            request:SetHTTPRequestHeaderValue(k, v)
        end
        if sign then
            request:SetHTTPRequestHeaderValue("dota-authKey", authKey)
        end
        if body ~= nil then
            request:SetHTTPRequestRawPostBody(options.mediaType or "application/json", body)
        end
        request:SetHTTPRequestAbsoluteTimeoutMS(config.ABSOLUTE_TIMEOUT)
        request:SetHTTPRequestNetworkActivityTimeout(config.NETWORK_ACTIVITY_TIMEOUT)
        local function send()
            return __TS__New(
                __TS__Promise,
                function(____, resolve, reject)
                    request:Send(function(result)
                        resolve(nil, result)
                    end)
                end
            )
        end
        return ____awaiter_resolve(
            nil,
            __TS__Await(send(nil))
        )
    end)
end
--- Request method
-- 
-- @param config The OpenAPI configuration object
-- @param options The request options from the service
-- @returns CancelablePromise<T>
-- @throws ApiError
____exports.request = function(____, config, options)
    return __TS__New(
        __TS__Promise,
        function(____, resolve, reject)
            return __TS__AsyncAwaiter(function(____awaiter_resolve)
                local ____try = __TS__AsyncAwaiter(function()
                    local url = getUrl(nil, config, options)
                    local body = getRequestBody(nil, options)
                    local headers = getHeaders(nil, config, options)
                    local should_sign = not __TS__ArrayIncludes(NoSignatureURLs, options.url)
                    local response = __TS__Await(____exports.sendRequest(
                        nil,
                        config,
                        options,
                        url,
                        body,
                        headers,
                        should_sign,
                        config.AUTHKEY
                    ))
                    throwError(nil, response)
                    if response.Body ~= nil then
                        local ____try = __TS__AsyncAwaiter(function()
                            local data = JSON:decode(response.Body)
                            if data and data.state == "ERROR" then
                                local ____reject_4 = reject
                                local ____data_errorCode_2 = data.errorCode
                                if ____data_errorCode_2 == nil then
                                    ____data_errorCode_2 = "UNKNOWN ERROR CODE"
                                end
                                local ____data_errorMessage_3 = data.errorMessage
                                if ____data_errorMessage_3 == nil then
                                    ____data_errorMessage_3 = "No Message"
                                end
                                ____reject_4(nil, {errorCode = ____data_errorCode_2, errorMessage = ____data_errorMessage_3})
                            else
                                if data ~= nil then
                                    resolve(nil, data)
                                end
                            end
                        end)
                        __TS__Await(____try.catch(
                            ____try,
                            function(____, e)
                                reject(nil, e)
                            end
                        ))
                    end
                end)
                __TS__Await(____try.catch(
                    ____try,
                    function(____, e)
                        reject(nil, e)
                    end
                ))
            end)
        end
    )
end
return ____exports
