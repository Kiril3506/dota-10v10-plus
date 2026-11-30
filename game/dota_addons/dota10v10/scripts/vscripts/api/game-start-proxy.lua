local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local __TS__ArrayPushArray = ____lualib.__TS__ArrayPushArray
local __TS__ArrayConcat = ____lualib.__TS__ArrayConcat
local __TS__Class = ____lualib.__TS__Class
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local __TS__Number = ____lualib.__TS__Number
local __TS__StringSplit = ____lualib.__TS__StringSplit
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local ____api_2Dhtml_2Dproxy = require("api.api-html-proxy")
local ApiHtmlProxy = ____api_2Dhtml_2Dproxy.ApiHtmlProxy
local GAME_START_PATH = "/game/start"
local PROXY_GAME_START_PATH = "/proxy/game-start"
local PROXY_PLAYER_INFO_PATH = "/proxy/player-info"
local PLAYER_INFO_INCLUDE = "member,property,heroAwakening"
--- 把按玩家拆开发出的 game-start / player-info 结果合并成与 /game/start 同构的响应。
-- 任一玩家有请求失败就整体丢弃这个玩家，不拼半份数据。
function ____exports.mergeGameStartResults(self, results)
    local players = {}
    local pointInfo = {}
    local dailyTasks
    local ga4Config
    for ____, result in ipairs(results) do
        do
            local gameStart = result.gameStart
            local playerInfo = result.playerInfo
            if not gameStart or not playerInfo or #gameStart.players == 0 then
                goto __continue3
            end
            local basePlayer = gameStart.players[1]
            players[#players + 1] = __TS__ObjectAssign({}, basePlayer, playerInfo)
            __TS__ArrayPushArray(pointInfo, gameStart.pointInfo)
            if gameStart.dailyTasks then
                dailyTasks = __TS__ArrayConcat(dailyTasks or ({}), gameStart.dailyTasks)
            end
            if not ga4Config and gameStart.ga4Config then
                ga4Config = gameStart.ga4Config
            end
        end
        ::__continue3::
    end
    if #players == 0 then
        return nil
    end
    return {players = players, pointInfo = pointInfo, dailyTasks = dailyTasks, ga4Config = ga4Config}
end
--- 把 /game/start 按玩家拆成 /proxy/game-start + /proxy/player-info 并行请求，再合并回原结构
____exports.GameStartProxy = __TS__Class()
local GameStartProxy = ____exports.GameStartProxy
GameStartProxy.name = "GameStartProxy"
function GameStartProxy.prototype.____constructor(self)
end
function GameStartProxy.Register(self)
    ApiClient:RegisterProxyHandler(GAME_START_PATH, ____exports.GameStartProxy.Handle)
end
function GameStartProxy.Handle(self, target, apiParameter, _pathParams, callbackFunc)
    local querys = apiParameter.querys or ({})
    local steamIds = ____exports.GameStartProxy:parseSteamIds(querys.steamIds)
    local matchId = querys.matchId or ""
    local version = querys.version or ""
    if #steamIds == 0 then
        print("[GameStartProxy] no steamIds to proxy")
        callbackFunc(nil, {StatusCode = 0, Body = ""})
        return
    end
    local results = __TS__ArrayMap(
        steamIds,
        function(____, steamId) return {steamId = steamId} end
    )
    local pending = #steamIds * 2
    local function finish()
        local merged = ____exports.mergeGameStartResults(nil, results)
        if not merged then
            print("[GameStartProxy] all players failed, giving up")
            callbackFunc(nil, {StatusCode = 0, Body = ""})
            return
        end
        callbackFunc(
            nil,
            {
                StatusCode = 200,
                Body = json.encode(merged)
            }
        )
    end
    local function onOneDone()
        pending = pending - 1
        if pending == 0 then
            finish(nil)
        end
    end
    __TS__ArrayForEach(
        steamIds,
        function(____, steamId, index)
            local record = results[index + 1]
            ApiHtmlProxy:Send(
                target,
                PROXY_GAME_START_PATH,
                {
                    steamIds = tostring(steamId),
                    matchId = matchId,
                    version = version
                },
                function(____, data)
                    record.gameStart = ____exports.GameStartProxy:decode(data, "game-start", steamId)
                    onOneDone(nil)
                end,
                function(____, reason)
                    print((("[GameStartProxy] steamId=" .. tostring(steamId)) .. " game-start proxy failed: ") .. reason)
                    onOneDone(nil)
                end
            )
            ApiHtmlProxy:Send(
                target,
                PROXY_PLAYER_INFO_PATH,
                {
                    steamId = tostring(steamId),
                    include = PLAYER_INFO_INCLUDE
                },
                function(____, data)
                    record.playerInfo = ____exports.GameStartProxy:decode(data, "player-info", steamId)
                    onOneDone(nil)
                end,
                function(____, reason)
                    print((("[GameStartProxy] steamId=" .. tostring(steamId)) .. " player-info proxy failed: ") .. reason)
                    onOneDone(nil)
                end
            )
        end
    )
end
function GameStartProxy.parseSteamIds(self, raw)
    if not raw then
        return {}
    end
    return __TS__ArrayFilter(
        __TS__ArrayMap(
            __TS__StringSplit(raw, ","),
            function(____, id) return __TS__Number(id) end
        ),
        function(____, id) return id > 0 end
    )
end
function GameStartProxy.decode(self, data, label, steamId)
    do
        local function ____catch()
            print(((("[GameStartProxy] steamId=" .. tostring(steamId)) .. " ") .. label) .. " decode failed")
            return true, nil
        end
        local ____try, ____hasReturned, ____returnValue = pcall(function()
            return true, (json.decode(data))
        end)
        if not ____try then
            ____hasReturned, ____returnValue = ____catch()
        end
        if ____hasReturned then
            return ____returnValue
        end
    end
end
return ____exports
