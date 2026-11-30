local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter
local __TS__Await = ____lualib.__TS__Await
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____GameConfig = require("modules.GameConfig")
local GameConfig = ____GameConfig.GameConfig
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local HttpMethod = ____api_2Dclient.HttpMethod
____exports.Analytics = __TS__Class()
local Analytics = ____exports.Analytics
Analytics.name = "Analytics"
function Analytics.prototype.____constructor(self)
    print("[Analytic] constructor")
    CustomGameEventManager:RegisterListener(
        "player_language",
        function(userId, event)
            ____exports.Analytics:ListenToPlayerLanguageEvent(userId, event)
        end
    )
    ListenToGameEvent(
        "game_rules_state_change",
        function()
            if GameRules:State_Get() == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
                ____exports.Analytics:SendUserLanguageStatistics()
            end
        end,
        self
    )
end
function Analytics.ListenToPlayerLanguageEvent(self, _userId, event)
    local playerId = event.PlayerID
    local language = event.language
    local steamId = PlayerResource:GetSteamAccountID(playerId)
    print((("[Analytic] ListenToPlayerLanguageEvent playerId " .. tostring(playerId)) .. " language ") .. language)
    local ____self_PLAYER_LANGUAGES_players_0 = self.PLAYER_LANGUAGES.players
    ____self_PLAYER_LANGUAGES_players_0[#____self_PLAYER_LANGUAGES_players_0 + 1] = {steamId = steamId, language = language}
end
function Analytics.SendUserLanguageStatistics(self)
    return __TS__AsyncAwaiter(function(____awaiter_resolve)
        ____exports.Analytics.PLAYER_LANGUAGES.matchId = tostring(GameRules:Script_GetMatchID())
        ____exports.Analytics.PLAYER_LANGUAGES.version = GameConfig.GAME_VERSION
        local apiParameter = {
            method = HttpMethod.POST,
            path = self.POST_PLAYER_LANGUAGE_URL,
            body = ____exports.Analytics.PLAYER_LANGUAGES,
            successFunc = function()
                print(("[Analytic] SendUserLanguageStatistics success for " .. tostring(#____exports.Analytics.PLAYER_LANGUAGES.players)) .. " players")
            end
        }
        ApiClient:sendWithRetry(apiParameter)
    end)
end
Analytics.POST_PLAYER_LANGUAGE_URL = "/analytics/player/language"
Analytics.PLAYER_LANGUAGES = {players = {}, matchId = "", version = ""}
Analytics = __TS__DecorateLegacy({reloadable}, Analytics)
____exports.Analytics = Analytics
return ____exports
