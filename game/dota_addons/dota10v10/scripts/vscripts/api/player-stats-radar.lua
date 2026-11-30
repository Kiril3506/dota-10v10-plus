local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local Set = ____lualib.Set
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local HttpMethod = ____api_2Dclient.HttpMethod
--- 玩家打开战绩页时取一次近期表现，结果只回给该玩家
____exports.PlayerStatsRadarApi = __TS__Class()
local PlayerStatsRadarApi = ____exports.PlayerStatsRadarApi
PlayerStatsRadarApi.name = "PlayerStatsRadarApi"
function PlayerStatsRadarApi.prototype.____constructor(self)
    CustomGameEventManager:RegisterListener(
        "player_stats_radar_request",
        function(_, event) return ____exports.PlayerStatsRadarApi:Load(event.PlayerID) end
    )
end
function PlayerStatsRadarApi.Load(self, playerId)
    local cached = ____exports.PlayerStatsRadarApi.results:get(playerId)
    if cached then
        ____exports.PlayerStatsRadarApi:Reply(playerId, cached)
        return
    end
    if ____exports.PlayerStatsRadarApi.pending:has(playerId) then
        return
    end
    local steamId = PlayerResource:GetSteamAccountID(playerId)
    if steamId <= 0 then
        ____exports.PlayerStatsRadarApi:Finish(playerId, {status = "failed", matchCount = 0, minMatchCount = 0})
        return
    end
    ____exports.PlayerStatsRadarApi.pending:add(playerId)
    ApiClient:sendWithRetry({
        method = HttpMethod.GET,
        path = ("/player/" .. tostring(steamId)) .. "/stats/radar",
        successFunc = function(____, data)
            local response = (json.decode(data))
            local result = {status = "ready", matchCount = response.matchCount, minMatchCount = response.minMatchCount}
            if response.radar then
                result.radar = response.radar
            end
            ____exports.PlayerStatsRadarApi:Finish(playerId, result)
        end,
        failureFunc = function(____, data)
            print((("[PlayerStatsRadarApi] steamId=" .. tostring(steamId)) .. " failed: ") .. data)
            ____exports.PlayerStatsRadarApi:Finish(playerId, {status = "failed", matchCount = 0, minMatchCount = 0})
        end
    })
end
function PlayerStatsRadarApi.Finish(self, playerId, result)
    ____exports.PlayerStatsRadarApi.pending:delete(playerId)
    ____exports.PlayerStatsRadarApi.results:set(playerId, result)
    ____exports.PlayerStatsRadarApi:Reply(playerId, result)
end
function PlayerStatsRadarApi.Reply(self, playerId, result)
    local player = PlayerResource:GetPlayer(playerId)
    if not player then
        return
    end
    CustomGameEventManager:Send_ServerToPlayer(player, "player_stats_radar_result", result)
end
PlayerStatsRadarApi.results = __TS__New(Map)
PlayerStatsRadarApi.pending = __TS__New(Set)
return ____exports
