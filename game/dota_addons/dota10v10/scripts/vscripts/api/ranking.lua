local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local HttpMethod = ____api_2Dclient.HttpMethod
local PlayerRanking = __TS__Class()
PlayerRanking.name = "PlayerRanking"
function PlayerRanking.prototype.____constructor(self)
end
____exports.Ranking = __TS__Class()
local Ranking = ____exports.Ranking
Ranking.name = "Ranking"
function Ranking.prototype.____constructor(self)
end
function Ranking.LoadRankingInfo(self)
    ApiClient:sendWithRetry({
        method = HttpMethod.GET,
        path = ____exports.Ranking.PLAYER_RANKING_URL,
        successFunc = ____exports.Ranking.LoadRankingSuccess,
        failureFunc = ____exports.Ranking.LoadRankingFailure,
        timeoutSeconds = 30
    })
end
function Ranking.LoadRankingSuccess(self, data)
    local playerRanking = (json.decode(data))
    ____exports.Ranking:SaveRankingToNetTable(playerRanking)
end
function Ranking.LoadRankingFailure(self, _)
    print("[Rank] LoadRanking failure")
end
function Ranking.SaveRankingToNetTable(self, playerRanking)
    CustomNetTables:SetTableValue("ranking_table", "topSteamIds", playerRanking.topSteamIds)
    CustomNetTables:SetTableValue("ranking_table", "rankScores", playerRanking.rankScores)
end
Ranking.PLAYER_RANKING_URL = "/player/ranking"
return ____exports
