local ____lualib = require("lualib_bundle")
local __TS__StringSplit = ____lualib.__TS__StringSplit
local __TS__Class = ____lualib.__TS__Class
local __TS__Iterator = ____lualib.__TS__Iterator
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____api_2Dclient_2Elocal = require("api.api-client.local")
local GetApiTarget = ____api_2Dclient_2Elocal.GetApiTarget
local GetForceProxy = ____api_2Dclient_2Elocal.GetForceProxy
local GetLocalHostAPIKEY = ____api_2Dclient_2Elocal.GetLocalHostAPIKEY
local ____api_2Droute = require("api.api-route")
local ApiRoute = ____api_2Droute.ApiRoute
____exports.HttpMethod = HttpMethod or ({})
____exports.HttpMethod.GET = "GET"
____exports.HttpMethod.POST = "POST"
____exports.HttpMethod.PUT = "PUT"
____exports.HttpMethod.DELETE = "DELETE"
--- 按注册的路由模式匹配请求路径，取出 `:` 开头那些段的值。
-- 代理路由把路径参数一律挪进 query，取出的值交给处理函数拼进去。
function ____exports.matchProxyPath(self, pattern, path)
    local patternParts = __TS__StringSplit(pattern, "/")
    local pathParts = __TS__StringSplit(path, "/")
    if #patternParts ~= #pathParts then
        return nil
    end
    local pathParams = {}
    do
        local i = 0
        while i < #patternParts do
            if (string.find(patternParts[i + 1], ":", nil, true) or 0) - 1 == 0 then
                pathParams[string.sub(patternParts[i + 1], 2)] = pathParts[i + 1]
            elseif patternParts[i + 1] ~= pathParts[i + 1] then
                return nil
            end
            i = i + 1
        end
    end
    return pathParams
end
function ____exports.isRetryableStatus(self, statusCode)
    return statusCode == 0 or statusCode == 429 or statusCode >= 500
end
____exports.ApiClient = __TS__Class()
local ApiClient = ____exports.ApiClient
ApiClient.name = "ApiClient"
function ApiClient.prototype.____constructor(self)
end
function ApiClient.GetServerAuthKey(self)
    local keyVersion = "v3"
    return GetDedicatedServerKeyV3(keyVersion)
end
function ApiClient.RegisterProxyHandler(self, pattern, handler)
    ____exports.ApiClient.proxyHandlers:set(pattern, handler)
end
function ApiClient.IsLocalhost(self)
    local apiKey = self:GetServerAuthKey()
    return apiKey == ____exports.ApiClient.LOCAL_APIKEY
end
function ApiClient.SelectRoute(self, onSelected)
    if IsInToolsMode() then
        local target = GetApiTarget(nil)
        if target ~= "auto" then
            self:setRoute(target, onSelected)
            return
        end
    end
    local selected = false
    local directDone = false
    local directProbeAvailable = false
    local directCountry
    local cnProxyDone = false
    local cnProxyAvailable = false
    local function select(____, nextTarget)
        if selected then
            return
        end
        selected = true
        self:setRoute(nextTarget, onSelected)
    end
    local function chooseWhenComplete()
        if not directDone or not cnProxyDone then
            return
        end
        select(
            nil,
            ApiRoute:ChooseTarget(directProbeAvailable, directCountry, cnProxyAvailable)
        )
    end
    self:sendTo(
        "direct",
        self:probeParameter(),
        function(____, result)
            directDone = true
            directProbeAvailable = result.StatusCode >= 200 and result.StatusCode < 300
            directCountry = self:GetProbeCountry(result)
            print((("[ApiClient] direct probe status=" .. tostring(result.StatusCode)) .. " country=") .. (directCountry or "unavailable"))
            if directCountry and not ApiRoute:IsProxyCountry(directCountry) then
                select(nil, "direct")
                return
            end
            chooseWhenComplete(nil)
        end
    )
    self:sendTo(
        "cn-proxy",
        self:probeParameter(),
        function(____, result)
            cnProxyDone = true
            cnProxyAvailable = result.StatusCode >= 200 and result.StatusCode < 300
            print("[ApiClient] cn-proxy probe status=" .. tostring(result.StatusCode))
            if not cnProxyAvailable then
                select(nil, "direct")
                return
            end
            chooseWhenComplete(nil)
        end
    )
end
function ApiClient.send(self, apiParameter, callbackFunc)
    self:sendTo(
        ApiRoute:GetTarget(),
        apiParameter,
        callbackFunc
    )
end
function ApiClient.sendWithRetry(self, apiParameter)
    local retryCount = 0
    local maxRetryTimes = apiParameter.retryTimes or ____exports.ApiClient.RETRY_TIMES
    local retry
    retry = function()
        self:send(
            apiParameter,
            function(____, result)
                print("[ApiClient] return with status code: " .. tostring(result.StatusCode))
                local is2xx = result.StatusCode >= 200 and result.StatusCode < 300
                local validate = apiParameter.validateResponse
                if is2xx and (not validate or validate(nil, result.Body)) then
                    apiParameter:successFunc(result.Body)
                    return
                end
                if is2xx then
                    print("[ApiClient] invalid response body: " .. result.Body)
                else
                    print("[ApiClient] failed response body: " .. result.Body)
                    if not ____exports.isRetryableStatus(nil, result.StatusCode) then
                        if apiParameter.failureFunc then
                            apiParameter:failureFunc(result.Body)
                        end
                        return
                    end
                end
                retryCount = retryCount + 1
                if retryCount < maxRetryTimes then
                    print("[ApiClient] getWithRetry retry " .. tostring(retryCount))
                    retry(nil)
                else
                    if apiParameter.failureFunc then
                        apiParameter:failureFunc(result.Body)
                    end
                end
            end
        )
    end
    retry(nil)
end
function ApiClient.sendThroughProxy(self, target, apiParameter, callbackFunc)
    if target == "cn-proxy" then
        print("[ApiClient] cn-proxy unavailable through client proxy")
        callbackFunc(nil, {StatusCode = 0, Body = ""})
        return
    end
    local proxy = ____exports.ApiClient:findProxyHandler(apiParameter.path)
    if not proxy then
        print("[ApiClient] http unavailable on this host")
        callbackFunc(nil, {StatusCode = 0, Body = ""})
        return
    end
    print(("[ApiClient] routing " .. apiParameter.path) .. " through client proxy")
    proxy:handler(target, apiParameter, proxy.pathParams, callbackFunc)
end
function ApiClient.findProxyHandler(self, path)
    local literal = ____exports.ApiClient.proxyHandlers:get(path)
    if literal then
        return {handler = literal, pathParams = {}}
    end
    for ____, ____value in __TS__Iterator(____exports.ApiClient.proxyHandlers) do
        local pattern = ____value[1]
        local handler = ____value[2]
        do
            if (string.find(pattern, ":", nil, true) or 0) - 1 < 0 then
                goto __continue40
            end
            local pathParams = ____exports.matchProxyPath(nil, pattern, path)
            if pathParams then
                return {handler = handler, pathParams = pathParams}
            end
        end
        ::__continue40::
    end
    return nil
end
function ApiClient.probeParameter(self)
    return {
        method = ____exports.HttpMethod.GET,
        path = self.PROBE_PATH,
        successFunc = function() return nil end,
        timeoutSeconds = self.PROBE_TIMEOUT_SECONDS
    }
end
function ApiClient.GetProbeCountry(self, result)
    if result.StatusCode < 200 or result.StatusCode >= 300 then
        return nil
    end
    do
        local function ____catch()
            return true, nil
        end
        local ____try, ____hasReturned, ____returnValue = pcall(function()
            local body = (json.decode(result.Body))
            return true, body.country
        end)
        if not ____try then
            ____hasReturned, ____returnValue = ____catch()
        end
        if ____hasReturned then
            return ____returnValue
        end
    end
end
function ApiClient.setRoute(self, target, onSelected)
    ApiRoute:SetTarget(target)
    print("[ApiClient] selected API route: " .. target)
    onSelected(nil)
end
function ApiClient.sendTo(self, target, apiParameter, callbackFunc)
    local method = apiParameter.method
    local path = apiParameter.path
    local querys = apiParameter.querys
    local body = apiParameter.body
    local timeoutSeconds = apiParameter.timeoutSeconds or ____exports.ApiClient.TIMEOUT_SECONDS
    local fullPath = path
    if querys then
        local parts = {}
        for key in pairs(querys) do
            parts[#parts + 1] = (key .. "=") .. querys[key]
        end
        if #parts > 0 then
            fullPath = fullPath .. ((string.find(path, "?", nil, true) or 0) - 1 >= 0 and "&" or "?") .. table.concat(parts, "&")
        end
    end
    local baseUrl = ApiRoute:GetBaseUrl(target)
    print(((((("[ApiClient] " .. method) .. " ") .. baseUrl) .. fullPath) .. " body ") .. json.encode(body))
    local forceProxy = IsInToolsMode() and GetForceProxy(nil)
    local ____forceProxy_0
    if forceProxy then
        ____forceProxy_0 = nil
    else
        ____forceProxy_0 = CreateHTTPRequestScriptVM(method, baseUrl .. fullPath)
    end
    local request = ____forceProxy_0
    if not request then
        ____exports.ApiClient:sendThroughProxy(target, apiParameter, callbackFunc)
        return
    end
    local apiKey = self:GetServerAuthKey()
    local isLocalhost = self:IsLocalhost()
    request:SetHTTPRequestNetworkActivityTimeout(timeoutSeconds)
    request:SetHTTPRequestAbsoluteTimeoutMS(timeoutSeconds * 1000)
    request:SetHTTPRequestHeaderValue(
        "x-api-key",
        isLocalhost and (GetLocalHostAPIKEY(nil) or apiKey) or apiKey
    )
    if body then
        request:SetHTTPRequestRawPostBody(
            "application/json",
            json.encode(body)
        )
    end
    request:Send(function(result)
        callbackFunc(nil, result)
    end)
end
ApiClient.TIMEOUT_SECONDS = 10
ApiClient.RETRY_TIMES = 3
ApiClient.PROBE_PATH = "/game/probe"
ApiClient.PROBE_TIMEOUT_SECONDS = 5
ApiClient.LOCAL_APIKEY = "Invalid_NotOnDedicatedServer"
ApiClient.proxyHandlers = __TS__New(Map)
return ____exports
