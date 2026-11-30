local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__StringTrim = ____lualib.__TS__StringTrim
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__StringSplit = ____lualib.__TS__StringSplit
local __TS__StringIncludes = ____lualib.__TS__StringIncludes
local ____exports = {}
local ____GameConfig = require("modules.GameConfig")
local GameConfig = ____GameConfig.GameConfig
local ____game_2Dend = require("modules.event.game-end.game-end")
local GameEnd = ____game_2Dend.GameEnd
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____awaken_2Dreplacer = require("modules.awaken.awaken-replacer")
local isAwakened = ____awaken_2Dreplacer.isAwakened
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local HttpMethod = ____api_2Dclient.HttpMethod
____exports.FEEDBACK_PATH = "/feedback"
local MAX_TOPICS = 2
local GAME_TOPICS = {
    "hero",
    "ability",
    "awaken",
    "item",
    "bot",
    "balance",
    "ui",
    "member",
    "lag",
    "launcher"
}
--- 收到玩家在反馈页点发送后，附上本局状态发给后端，并把结果回给该玩家
____exports.FeedbackApi = __TS__Class()
local FeedbackApi = ____exports.FeedbackApi
FeedbackApi.name = "FeedbackApi"
function FeedbackApi.prototype.____constructor(self)
    CustomGameEventManager:RegisterListener(
        "feedback_submit",
        function(_, event) return ____exports.FeedbackApi:Submit(event) end
    )
end
function FeedbackApi.Submit(self, event)
    local playerId = event.PlayerID
    local ____type = event.type == "suggestion" and "suggestion" or "problem"
    local description = __TS__StringTrim(event.description or "")
    if description == "" then
        ____exports.FeedbackApi:Reply(playerId, "failed")
        return
    end
    local body = {
        source = "game",
        type = ____type,
        topics = ____exports.FeedbackApi:ParseTopics(event.topics or ""),
        mapVersion = GameConfig.GAME_VERSION,
        gameState = ____exports.FeedbackApi:BuildGameState(playerId)
    }
    if description ~= "" then
        body.description = description
    end
    local steamId = PlayerResource:GetSteamAccountID(playerId)
    if steamId > 0 then
        body.steamId = steamId
    end
    ApiClient:sendWithRetry({
        method = HttpMethod.POST,
        path = ____exports.FEEDBACK_PATH,
        body = body,
        retryTimes = 1,
        successFunc = function() return ____exports.FeedbackApi:Reply(playerId, "sent") end,
        failureFunc = function(____, data) return ____exports.FeedbackApi:Reply(
            playerId,
            ____exports.FeedbackApi:ClassifyFailure(data)
        ) end
    })
end
function FeedbackApi.ParseTopics(self, topics)
    local result = {}
    for ____, topic in ipairs(__TS__StringSplit(topics, ",")) do
        if #result >= MAX_TOPICS then
            break
        end
        if __TS__ArrayIncludes(GAME_TOPICS, topic) and not __TS__ArrayIncludes(result, topic) then
            result[#result + 1] = topic
        end
    end
    return result
end
function FeedbackApi.BuildGameState(self, playerId)
    local playerCount = 0
    PlayerHelper:ForEachPlayer(function(____, id)
        if PlayerResource:GetSteamAccountID(id) > 0 then
            playerCount = playerCount + 1
        end
    end)
    local gameTime = math.max(
        0,
        GameRules:GetDOTATime(false, false)
    )
    local loadingStatus = CustomNetTables:GetTableValue("loading_status", "loading_status")
    local ____math_floor_result_4 = math.floor(gameTime * 1000 + 0.5)
    local ____math_max_result_5 = math.max(1, playerCount)
    local ____opt_0 = CustomNetTables:GetTableValue("game_difficulty", "all")
    local state = {
        gameTimeMsec = ____math_floor_result_4,
        playerCount = ____math_max_result_5,
        difficulty = ____opt_0 and ____opt_0.difficulty,
        gameOptions = GameEnd:BuildGameOptions(),
        localHost = ApiClient:IsLocalhost(),
        offline = (loadingStatus and loadingStatus.status) == 3
    }
    local ____opt_6 = PlayerResource:GetPlayer(playerId)
    local hero = ____opt_6 and ____opt_6:GetAssignedHero()
    if not hero then
        return state
    end
    state.heroName = PlayerResource:GetSelectedHeroName(playerId)
    state.level = hero:GetLevel()
    state.awaken = isAwakened(nil, hero) and 1 or 0
    state.strength = math.floor(hero:GetStrength())
    state.agility = math.floor(hero:GetAgility())
    state.intellect = math.floor(hero:GetIntellect(false))
    local loadout = {steamId = PlayerResource:GetSteamAccountID(playerId)}
    GameEnd:FillLoadout(loadout, hero)
    state.items = loadout.items
    state.neutralItem = loadout.neutralItem
    state.neutralPassiveItem = loadout.neutralPassiveItem
    state.abilities = loadout.abilities
    return state
end
function FeedbackApi.ClassifyFailure(self, data)
    if __TS__StringIncludes(data, "daily_limit_reached") then
        return "daily_limit_reached"
    end
    if __TS__StringIncludes(data, "too_many_reports") then
        return "too_many_reports"
    end
    return "failed"
end
function FeedbackApi.Reply(self, playerId, result)
    print((("[FeedbackApi] player " .. tostring(playerId)) .. " result=") .. result)
    local player = PlayerResource:GetPlayer(playerId)
    if not player then
        return
    end
    CustomGameEventManager:Send_ServerToPlayer(player, "feedback_result", {result = result})
end
return ____exports
