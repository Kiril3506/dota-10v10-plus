local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local ____exports = {}
local ____awaken_2Dconfig = require("modules.awaken.awaken-config")
local getAwakenHeroNames = ____awaken_2Dconfig.getAwakenHeroNames
local ____awaken_2Drandom = require("modules.awaken.awaken-random")
local AWAKEN_RANDOM_CANDIDATE_COUNT = ____awaken_2Drandom.AWAKEN_RANDOM_CANDIDATE_COUNT
local pickRandomCandidates = ____awaken_2Drandom.pickRandomCandidates
local ____awaken_2Dreplacer = require("modules.awaken.awaken-replacer")
local applyAwakenByHero = ____awaken_2Dreplacer.applyAwakenByHero
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local HttpMethod = ____api_2Dclient.HttpMethod
local ____player = require("api.player")
local Player = ____player.Player
--- 积分解锁英雄觉醒：支持勇士积分与会员积分两种支付方式，由前端在确认弹窗中选择并透传
-- useMemberPoint。失败原因（英雄名无效/已觉醒/积分不足/玩家不存在）均由前端发请求前预判规避，
-- 故失败时不区分文案，仅打日志。
-- 
-- 随机抽选（半价）：候选集由 API 账号级持久化，game 侧只负责建议候选与展示。
-- 半价由 API 内部按「heroName 命中候选集」派生，认领仍走同一直购端点、IF 不变。
____exports.PlayerHeroAwakeningApi = __TS__Class()
local PlayerHeroAwakeningApi = ____exports.PlayerHeroAwakeningApi
PlayerHeroAwakeningApi.name = "PlayerHeroAwakeningApi"
function PlayerHeroAwakeningApi.prototype.____constructor(self)
    CustomGameEventManager:RegisterListener(
        "awaken_unlock_hero",
        function(_, event) return self:onUnlockHero(event) end
    )
    CustomGameEventManager:RegisterListener(
        "awaken_random_request",
        function(_, event) return self:onRandomRequest(event) end
    )
end
function PlayerHeroAwakeningApi.prototype.onUnlockHero(self, event)
    local playerId = event.PlayerID
    local steamId = PlayerResource:GetSteamAccountID(playerId)
    ApiClient:sendWithRetry({
        method = HttpMethod.PUT,
        path = ("/player/" .. tostring(steamId)) .. "/hero-awakening",
        body = {heroName = event.heroName, useMemberPoint = event.useMemberPoint == 1},
        successFunc = function(____, data)
            ____exports.PlayerHeroAwakeningApi:UnlockSuccess(data, playerId, steamId, event.heroName)
            CustomNetTables:SetTableValue(
                "awaken_random",
                tostring(steamId),
                {}
            )
        end,
        failureFunc = function(____, data) return ____exports.PlayerHeroAwakeningApi:UnlockFailure(data, playerId) end
    })
end
function PlayerHeroAwakeningApi.prototype.onRandomRequest(self, event)
    local playerId = event.PlayerID
    local steamId = PlayerResource:GetSteamAccountID(playerId)
    local awakenedHeroes = Player:GetAwakenedHeroes(steamId)
    local candidates = pickRandomCandidates(
        nil,
        getAwakenHeroNames(nil),
        awakenedHeroes,
        AWAKEN_RANDOM_CANDIDATE_COUNT
    )
    if #candidates < AWAKEN_RANDOM_CANDIDATE_COUNT then
        return
    end
    ApiClient:sendWithRetry({
        method = HttpMethod.PUT,
        path = ("/player/" .. tostring(steamId)) .. "/hero-awakening/random",
        body = {candidates = candidates},
        successFunc = function(____, data)
            local result = (json.decode(data))
            CustomNetTables:SetTableValue(
                "awaken_random",
                tostring(steamId),
                {candidates = result.candidates}
            )
        end,
        failureFunc = function(____, data) return print("[PlayerHeroAwakening] random request failed: " .. data) end
    })
end
function PlayerHeroAwakeningApi.UnlockSuccess(self, data, playerId, steamId, heroName)
    local player = (json.decode(data))
    Player:MergePlayerInfo(player)
    local awakenConfirmed = __TS__ArrayIncludes(
        Player:GetAwakenedHeroes(steamId),
        heroName
    )
    local hero = PlayerResource:GetSelectedHeroEntity(playerId)
    if hero and awakenConfirmed and hero:GetUnitName() == heroName then
        applyAwakenByHero(nil, hero)
    end
    ____exports.PlayerHeroAwakeningApi:notifyResult(playerId)
end
function PlayerHeroAwakeningApi.UnlockFailure(self, data, playerId)
    print("[PlayerHeroAwakening] UnlockHero failed: " .. data)
    ____exports.PlayerHeroAwakeningApi:notifyResult(playerId)
end
function PlayerHeroAwakeningApi.notifyResult(self, playerId)
    local player = PlayerResource:GetPlayer(playerId)
    if player then
        CustomGameEventManager:Send_ServerToPlayer(player, "awaken_unlock_result", {})
    end
end
return ____exports
